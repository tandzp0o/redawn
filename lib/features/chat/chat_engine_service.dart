import 'dart:math';
import 'package:redawn/features/empathy/persona_addressing.dart';

class ChatPromptChip {
  const ChatPromptChip({
    required this.id,
    required this.label,
    required this.message,
  });

  final String id;
  final String label;
  final String message;
}

const List<ChatPromptChip> kQuickChatPrompts = [
  ChatPromptChip(
    id: 'stress',
    label: '😮‍💨 Áp lực quá',
    message: 'Hôm nay công việc áp lực và nhiều thứ dồn lại quá...',
  ),
  ChatPromptChip(
    id: 'tired',
    label: '🪫 Hết pin rồi',
    message: 'Mình thấy mệt mỏi và cạn năng lượng quá, chẳng muốn làm gì.',
  ),
  ChatPromptChip(
    id: 'sad',
    label: '🌧️ Hơi buồn',
    message: 'Tự dưng hôm nay lòng chùng xuống, thấy hơi buồn và cô đơn.',
  ),
  ChatPromptChip(
    id: 'procrastinate',
    label: '🌀 Chưa muốn bắt đầu',
    message: 'Biết có việc cần làm nhưng cứ trì hoãn mãi không bắt đầu nổi.',
  ),
  ChatPromptChip(
    id: 'proud',
    label: '✨ Vừa xong việc!',
    message: 'Mình vừa hoàn thành xong một việc khá quan trọng rồi đó!',
  ),
  ChatPromptChip(
    id: 'insomnia',
    label: '🌙 Khó ngủ',
    message: 'Khuya rồi mà đầu óc vẫn suy nghĩ nhiều, khó ngủ quá.',
  ),
  ChatPromptChip(
    id: 'story',
    label: '📻 Động viên mình đi',
    message: 'Nói vài lời thật dịu dàng động viên mình hôm nay đi.',
  ),
];

class ChatReply {
  const ChatReply({
    required this.text,
    required this.moodTag,
    this.suggestedActionType,
    this.suggestedActionLabel,
    this.triggerReason = 'tap_random',
  });

  final String text;
  final String moodTag;
  /// 'open_radio' | 'breathing' | 'reschedule_light' | 'focus_15'
  final String? suggestedActionType;
  final String? suggestedActionLabel;
  final String triggerReason;
}

/// 100% local, zero-telemetry Vietnamese empathetic multi-turn conversation
/// engine. Classifies mood/topic from free Vietnamese text and responds in
/// rich multi-sentence character voice with helpful follow-up questions &
/// actionable micro-tools.
class LocalChatEngineService {
  static final Random _rng = Random();

  static String detectIntent(String rawText) {
    final s = rawText.toLowerCase().trim();
    if (s.isEmpty) return 'general';

    bool hasAny(List<String> keys) => keys.any((k) => s.contains(k));

    if (hasAny(['ngủ', 'khuya', 'mất ngủ', 'đêm', 'chăn', 'nằm mãi'])) {
      return 'insomnia';
    }
    if (hasAny(['áp lực', 'stress', 'deadline', 'sếp', 'ngợp', 'quá tải', 'rối', 'nhiều việc', 'dồn'])) {
      return 'stress';
    }
    if (hasAny(['buồn', 'khóc', 'cô đơn', 'tủi', 'chán đời', 'trống rỗng', 'chùng xuống', 'tệ', 'thất vọng'])) {
      return 'sad';
    }
    if (hasAny(['mệt', 'cạn pin', 'kiệt sức', 'oải', 'buồn ngủ', 'đuối', 'hết sức', 'hết pin'])) {
      return 'tired';
    }
    if (hasAny(['lười', 'trì hoãn', 'không muốn làm', 'chưa muốn', 'mất tập trung', 'chán làm'])) {
      return 'procrastinate';
    }
    if (hasAny(['xong rồi', 'hoàn thành', 'vui', 'hạnh phúc', 'tốt lắm', 'đạt được', 'thành công', 'đỉnh', 'tuyệt'])) {
      return 'proud';
    }
    if (hasAny(['động viên', 'radio', 'đài', 'an ủi', 'kể chuyện', 'lời chúc', 'chữa lành'])) {
      return 'radio_request';
    }
    if (hasAny(['cảm ơn', 'thanks', 'iu', 'yêu', 'thương', 'tốt quá'])) {
      return 'gratitude';
    }
    if (hasAny(['chào', 'hello', 'hi ', 'ê ', 'ơi'])) {
      return 'greeting';
    }
    return 'general';
  }

  static ChatReply generateReply({
    required String userText,
    required String personaId,
    required PersonaAddressing addr,
    required int pendingCount,
    List<String> recentCompanionReplies = const [],
  }) {
    final intent = detectIntent(userText);
    final g = addr.greetingCall;
    final u = addr.userPronoun;
    final c = addr.companionPronoun;

    final candidates = _buildCandidates(
      intent: intent,
      personaId: personaId,
      g: g,
      u: u,
      c: c,
      pendingCount: pendingCount,
      userText: userText,
    );

    // Avoid repeating the immediately previous response so multi-turn chat feels fresh.
    final fresh = candidates
        .where((r) => !recentCompanionReplies.take(3).contains(r.text))
        .toList();
    final pool = fresh.isNotEmpty ? fresh : candidates;
    final chosen = pool[_rng.nextInt(pool.length)];
    final chatTrigger = switch (intent) {
      'stress' => 'chat_stress',
      'sad' => 'chat_sad',
      'tired' => 'chat_tired',
      'procrastinate' => 'chat_procrastinate',
      'proud' => 'chat_proud',
      'insomnia' => 'chat_insomnia',
      'greeting' => 'chat_greeting',
      'gratitude' => 'chat_gratitude',
      _ => 'chat_general',
    };
    return ChatReply(
      text: chosen.text,
      moodTag: chosen.moodTag,
      suggestedActionType: chosen.suggestedActionType,
      suggestedActionLabel: chosen.suggestedActionLabel,
      triggerReason: chatTrigger,
    );
  }

  static List<ChatReply> _buildCandidates({
    required String intent,
    required String personaId,
    required String g,
    required String u,
    required String c,
    required int pendingCount,
    required String userText,
  }) {
    final isCeo = personaId == 'cold_ceo_male';
    final isButler = personaId == 'attentive_butler';
    final isMochi = personaId == 'mochi_cat';
    final isCheer = personaId == 'cheerful_female';

    switch (intent) {
      case 'stress':
        if (isCeo) {
          return [
            ChatReply(
              text:
                  'Nghe anh này, em đang ôm quá nhiều thứ cùng lúc rồi đấy. Không ai bắt em phải giải quyết xong tất cả ngay lập tức đâu.\n\nNói anh nghe: trong mớ việc đó, thứ gì đang làm em nặng đầu nhất? Chọn đúng 1 thứ thôi, còn mấy việc nhẹ để anh gạt sang mai cho.',
              moodTag: 'stress',
              suggestedActionType: 'reschedule_light',
              suggestedActionLabel: 'Dời 2 việc nhẹ sang mai',
              triggerReason: 'manual_mood_overwhelmed',
            ),
            const ChatReply(
              text:
                  'Dừng gõ bàn phím 1 phút đi em. Hít một hơi sâu rồi thả lỏng vai xuống.\n\nÁp lực chỉ đáng sợ khi em nhìn cả tảng đá lớn. Bẻ nó ra thành một bước nhỏ 10 phút — anh ngồi ngay đây canh giờ cho em.',
              moodTag: 'stress',
              suggestedActionType: 'breathing',
              suggestedActionLabel: 'Thở dịu 4-7-8 (1 phút)',
              triggerReason: 'manual_mood_overwhelmed',
            ),
          ];
        }
        if (isButler) {
          return [
            ChatReply(
              text:
                  'Thưa $g, $c hiểu cảm giác mọi thứ dồn dập cùng lúc thật sự rất ngột ngạt ạ.\n\nXin $u cho phép $c dời bớt các việc phụ sang ngày mai, để hôm nay $u chỉ cần tập trung vào duy nhất 1 hạng mục ưu tiên. Hiện điều gì đang khiến $g bận lòng nhất ạ?',
              moodTag: 'stress',
              suggestedActionType: 'reschedule_light',
              suggestedActionLabel: 'Dời 2 việc nhẹ sang mai',
              triggerReason: 'manual_mood_overwhelmed',
            ),
          ];
        }
        return [
          ChatReply(
            text:
                'Thương $g quá... nghe thôi $c đã thấy vai $u đang căng cứng lên rồi.\n\nMình tạm dừng 30 giây nhé, không cần cố tỏ ra ổn đâu. Kể $c nghe chuyện gì đang làm $u áp lực nhất nào, hay tụi mình dời bớt mấy việc nhẹ sang mai cho thoáng đầu trước nhé?',
            moodTag: 'stress',
            suggestedActionType: 'reschedule_light',
            suggestedActionLabel: 'Dời 2 việc nhẹ sang mai',
            triggerReason: 'manual_mood_overwhelmed',
          ),
          ChatReply(
            text:
                'Khi áp lực dồn tới, đầu óc mình giống như mở 20 tab trình duyệt cùng lúc vậy đó $g.\n\nThử hít sâu cùng $c vài nhịp cho dịu tim lại đã, rồi mình đóng bớt 19 tab lại — chỉ làm đúng 1 việc nhỏ nhất thôi nhé!',
            moodTag: 'stress',
            suggestedActionType: 'breathing',
            suggestedActionLabel: 'Thở chậm 4-7-8 cùng nhau',
            triggerReason: 'manual_mood_overwhelmed',
          ),
        ];

      case 'sad':
        if (isCeo) {
          return [
            const ChatReply(
              text:
                  'Lại đây. Hôm nay không cần phải cười gượng hay giải thích gì hết.\n\nEm có quyền thấy buồn, có quyền thấy mệt. Ngồi yên một lát, nghe một đoạn đài ngắn có nhạc dịu cho nhẹ lòng — anh ở ngay đây, không đi đâu cả.',
              moodTag: 'sad',
              suggestedActionType: 'open_radio',
              suggestedActionLabel: 'Nghe Đài chữa lành 25s',
              triggerReason: 'manual_mood_low',
            ),
          ];
        }
        if (isMochi) {
          return [
            ChatReply(
              text:
                  'Meo... sao $g lại buồn vậy nè? Lại đây $c dụi đầu vào tay $u rồi phát tiếng rừ rừ sưởi ấm cho nha.\n\n$u có muốn kể nhỏ cho $c nghe chuyện hôm nay không, hay mình mở Đài phát thanh có nhạc êm nghe cho đỡ chông chênh nhé?',
              moodTag: 'sad',
              suggestedActionType: 'open_radio',
              suggestedActionLabel: 'Mở Đài chữa lành 25s',
              triggerReason: 'manual_mood_low',
            ),
          ];
        }
        return [
          ChatReply(
            text:
                '$g ơi, ôm $u một cái thật chặt qua màn hình nhé.\n\nNhững ngày lòng tự dưng chùng xuống thật sự rất khó gọi tên... $u không hề cô đơn đâu, có $c ở ngay đây nghe $u kể mọi thứ, dù vụn vặt đến mấy.',
            moodTag: 'sad',
            suggestedActionType: 'open_radio',
            suggestedActionLabel: 'Nghe Đài chữa lành 25s',
            triggerReason: 'manual_mood_low',
          ),
          ChatReply(
            text:
                'Cảm ơn $g vì đã nói thật cảm xúc của mình thay vì giấu kín.\n\nNếu muốn khóc một chút hay im lặng một chút cũng hoàn toàn ổn mà. $u có muốn nghe một đoạn Đài phát thanh dịu nhẹ kèm tiếng mưa cho lòng êm lại không?',
            moodTag: 'sad',
            suggestedActionType: 'open_radio',
            suggestedActionLabel: 'Nghe Đài mưa rơi 25s',
            triggerReason: 'manual_mood_low',
          ),
        ];

      case 'tired':
        return [
          ChatReply(
            text: isCeo
                ? 'Kiệt sức rồi thì nghỉ. Cơ thể đang báo động mà em còn cố gồng làm gì?\n\nUống một ly nước ấm, tựa lưng nhắm mắt 10 phút. Mấy việc nhẹ để mai giải quyết, nghe lời anh đi.'
                : 'Pin trong người báo đỏ rồi đó $g ơi. Hôm nay $u đã đi một chặng đủ dài rồi.\n\nĐừng tự trách mình vì thấy mệt nhé — điện thoại hết pin còn phải cắm sạc nữa là con người. Uống ngụm nước ấm, nghe chút nhạc dịu rồi nghỉ ngơi nha?',
            moodTag: 'tired',
            suggestedActionType: 'open_radio',
            suggestedActionLabel: 'Nghe Đài nạp pin 20s',
            triggerReason: 'manual_mood_low',
          ),
          ChatReply(
            text:
                'Hôm nay còn $pendingCount việc nhưng sức khỏe của $g vẫn đứng số 1.\n\nHay mình cho phép hôm nay làm ở chế độ tiết kiệm pin: dời bớt việc nhẹ sang mai và chỉ giữ lại 1 việc bé xíu thôi, $u thấy nhẹ người hơn không?',
            moodTag: 'tired',
            suggestedActionType: 'reschedule_light',
            suggestedActionLabel: 'Dời 2 việc nhẹ sang mai',
            triggerReason: 'manual_mood_low',
          ),
        ];

      case 'procrastinate':
        return [
          ChatReply(
            text: isCheer
                ? 'Hihi bắt quả tang $g đang rơi vào vòng xoáy "để 5 phút nữa làm" rồi nha!\n\nBí kíp siêu dễ nè: đừng nghĩ phải làm xong hết, chỉ giao kèo với $c mở ra làm đúng 5 phút thôi. Hết 5 phút muốn nghỉ $c cho nghỉ liền!'
                : 'Trì hoãn thường không phải vì $g lười đâu, mà vì bộ não đang thấy việc đó hơi lớn hoặc hơi mệt để khởi động.\n\nThử làm bản nháp thật xấu trong đúng 10 phút thôi nhé? $c bật hẹn giờ nhẹ cùng $u nha.',
            moodTag: 'procrastinate',
            suggestedActionType: 'focus_15',
            suggestedActionLabel: 'Khởi động nhẹ 10–15p',
            triggerReason: 'task_reschedule_pileup',
          ),
        ];

      case 'proud':
        return [
          ChatReply(
            text: isCeo
                ? 'Khá lắm. Anh biết em làm được mà — nhìn cách em kiên trì xử lý xong việc đó thật sự rất đáng khen.\n\nGiờ thì đừng vội lao vào việc tiếp theo ngay. Ngồi thở 5 phút rồi tự thưởng cho mình một chút gì ngon đi.'
                : 'Woaaa giỏi quá trời luôn $g ơi!! Nghe tin này mà $c vui rạng rỡ cả lên luôn nè!\n\n$u nhớ dừng lại vài giây để thật sự cảm nhận niềm vui này nhé — $u hoàn toàn xứng đáng được khen ngợi. Tối nay định tự thưởng gì cho mình nào?',
            moodTag: 'proud',
            suggestedActionType: 'open_radio',
            suggestedActionLabel: 'Nghe Đài chúc mừng 20s',
            triggerReason: 'heavy_task_completed',
          ),
        ];

      case 'insomnia':
        return [
          ChatReply(
            text: isCeo
                ? 'Đầu óc em lại quay cuồng chuyện ngày mai nữa rồi phải không?\n\nChuyện ngày mai để sáng mai thức dậy rồi tính. Giờ đặt điện thoại sang bên, mở Đài Đêm Khuya nghe hộp nhạc nhẹ rồi nhắm mắt lại cho anh.'
                : 'Đêm khuya thường làm mọi suy nghĩ nhỏ bé trở nên to lớn hơn thực tế đó $g.\n\nThử viết hết điều đang làm $u trăn trở vào đây coi như gửi $c giữ hộ tới sáng mai nhé. Rồi mình mở Đài Đêm Khuya nghe hộp nhạc ru ngủ nha?',
            moodTag: 'insomnia',
            suggestedActionType: 'open_radio',
            suggestedActionLabel: 'Mở Đài Đêm Khuya 24s',
            triggerReason: 'late_night_overtime',
          ),
        ];

      case 'radio_request':
        return [
          ChatReply(
            text:
                'Để $c bật ngay một số **Đài phát thanh ReDawn** riêng cho $g nhé!\n\nCó nhạc nền dịu nhẹ kèm lời chúc bình an dài 20–25 giây — $u cứ thả lỏng vai rồi lắng nghe trọn vẹn nha.',
            moodTag: 'radio',
            suggestedActionType: 'open_radio',
            suggestedActionLabel: 'Phát Đài động lực ngay',
            triggerReason: 'morning_greeting',
          ),
        ];

      case 'gratitude':
        return [
          ChatReply(
            text: isCeo
                ? 'Không cần khách sáo với anh. Em thấy nhẹ lòng hơn là tốt rồi — có chuyện gì cứ quay lại nói với anh bất cứ lúc nào.'
                : 'Nghe $g nói vậy mà $c thấy ấm lòng quá luôn nè! $c luôn ở ngay đây bất cứ khi nào $u cần một người lắng nghe nhé.',
            moodTag: 'warm',
            triggerReason: 'closing',
          ),
        ];

      case 'greeting':
        return [
          ChatReply(
            text:
                'Chào $g! $c đang chờ $u đây nè. Hôm nay tâm trạng của $u từ 1 đến 10 đang ở mức nào rồi? Có chuyện gì vui hay hơi mệt cứ kể $c nghe nha.',
            moodTag: 'greeting',
            suggestedActionType: 'open_radio',
            suggestedActionLabel: 'Nghe số Đài hôm nay',
            triggerReason: 'morning_greeting',
          ),
        ];

      default:
        final snippet = userText.trim().length > 42
            ? '${userText.trim().substring(0, 42)}...'
            : userText.trim();
        return [
          ChatReply(
            text: isCeo
                ? 'Anh nghe rồi — "$snippet".\n\nCứ nói tiếp đi, anh đang lắng nghe em đây. Chuyện này khiến em thấy nhẹ nhõm hơn hay đang làm em băn khoăn điều gì?'
                : '$c đã nghe kỹ điều $g vừa chia sẻ rồi nè: "$snippet".\n\nCảm ơn $u đã tâm sự cùng $c. Sau khi nói ra điều này, trong lòng $u có thấy nhẹ hơn một chút không? Kể tiếp cho $c nghe nếu $u muốn nhé!',
            moodTag: 'general',
            suggestedActionType: 'open_radio',
            suggestedActionLabel: 'Nghe 1 số Đài nhẹ nhàng',
            triggerReason: 'tap_random',
          ),
          ChatReply(
            text:
                'Mình hiểu mà $g... nhiều khi chỉ cần có một góc thật riêng tư để gõ ra hết những gì trong đầu là đã đỡ nặng lòng đi một nửa rồi.\n\nHiện $u còn $pendingCount việc hôm nay — $u muốn tụi mình trò chuyện thêm một lát hay bật Đài phát thanh kèm nhạc êm để nghỉ đầu?',
            moodTag: 'general',
            suggestedActionType: 'breathing',
            suggestedActionLabel: 'Thở chậm thư giãn 1 phút',
            triggerReason: 'tap_random',
          ),
        ];
    }
  }
}
