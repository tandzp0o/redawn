import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';

class ChatPromptChip {
  const ChatPromptChip({
    required this.id,
    required this.category,
    required this.label,
    required this.message,
  });

  final String id;
  /// 'mood' | 'work' | 'healing'
  final String category;
  final String label;
  final String message;
}

const List<({String id, String label})> kChatPromptCategories = [
  (id: 'mood', label: 'Tâm trạng'),
  (id: 'work', label: 'Công việc & Học tập'),
  (id: 'healing', label: 'Chữa lành & Đêm khuya'),
];

const List<ChatPromptChip> kQuickChatPrompts = [
  // Mood
  ChatPromptChip(
    id: 'sad',
    category: 'mood',
    label: '🌧️ Hơi buồn',
    message: 'Tự dưng hôm nay lòng chùng xuống, thấy hơi buồn quá.',
  ),
  ChatPromptChip(
    id: 'loneliness',
    category: 'mood',
    label: '🫂 Thấy lẻ loi',
    message: 'Hôm nay mình thấy cô đơn và lẻ loi, chẳng có ai hiểu cả.',
  ),
  ChatPromptChip(
    id: 'self_doubt',
    category: 'mood',
    label: '🪞 Tự ti quá',
    message: 'Mình thấy tự ti và kém cỏi, thua kém mọi người xung quanh.',
  ),
  ChatPromptChip(
    id: 'relationship',
    category: 'mood',
    label: '💔 Chuyện tình cảm',
    message: 'Chuyện tình cảm với người thân bạn bè hôm nay làm mình tổn thương.',
  ),
  ChatPromptChip(
    id: 'small_joy',
    category: 'mood',
    label: '🌷 Niềm vui nhỏ',
    message: 'Hôm nay mình gặp một niềm vui nhỏ rất dễ thương, trời đẹp lắm!',
  ),
  ChatPromptChip(
    id: 'gratitude',
    category: 'mood',
    label: '🤍 Cảm ơn nhé',
    message: 'Cảm ơn cậu nhiều lắm, nghe xong thấy ấm lòng hơn hẳn.',
  ),

  // Work & Study
  ChatPromptChip(
    id: 'stress',
    category: 'work',
    label: '😮‍💨 Áp lực deadline',
    message: 'Hôm nay công việc áp lực deadline và nhiều thứ dồn lại quá...',
  ),
  ChatPromptChip(
    id: 'burnout',
    category: 'work',
    label: '🔥 Kiệt sức rồi',
    message: 'Mình thấy kiệt sức kéo dài, trống rỗng và chỉ muốn bỏ cuộc thôi.',
  ),
  ChatPromptChip(
    id: 'tired',
    category: 'work',
    label: '🪫 Hết pin',
    message: 'Mình thấy mệt mỏi và cạn năng lượng quá, đau lưng mỏi mắt rồi.',
  ),
  ChatPromptChip(
    id: 'procrastinate',
    category: 'work',
    label: '🌀 Đang trì hoãn',
    message: 'Biết có việc cần làm nhưng cứ trì hoãn mãi không bắt đầu nổi.',
  ),
  ChatPromptChip(
    id: 'need_discipline',
    category: 'work',
    label: '⏰ Nhắc tập trung',
    message: 'Nhắc mình nghiêm khắc để quay lại tập trung làm việc ngay đi!',
  ),
  ChatPromptChip(
    id: 'proud',
    category: 'work',
    label: '✨ Vừa xong việc!',
    message: 'Mình vừa hoàn thành xong một việc khá quan trọng rồi đó!',
  ),

  // Healing & Late Night
  ChatPromptChip(
    id: 'overthinking',
    category: 'healing',
    label: '💭 Suy nghĩ nhiều',
    message: 'Đầu óc mình cứ suy nghĩ quá nhiều, lo quẩn quanh không dừng được.',
  ),
  ChatPromptChip(
    id: 'anxiety_future',
    category: 'healing',
    label: '🌫️ Lo tương lai',
    message: 'Mình thấy hoang mang tương lai, sợ thất bại và mất phương hướng.',
  ),
  ChatPromptChip(
    id: 'insomnia',
    category: 'healing',
    label: '🌙 Khó ngủ',
    message: 'Khuya rồi mà đầu óc vẫn trằn trọc, khó ngủ quá.',
  ),
  ChatPromptChip(
    id: 'night_reflection',
    category: 'healing',
    label: '🕯️ Tổng kết ngày',
    message: 'Cuối ngày rồi, cùng mình nhìn lại hôm nay chút nhé.',
  ),
  ChatPromptChip(
    id: 'morning_checkin',
    category: 'healing',
    label: '🌤️ Chào buổi sáng',
    message: 'Chào buổi sáng, hôm nay cùng nhau bắt đầu ngày mới nhẹ nhàng nhé.',
  ),
  ChatPromptChip(
    id: 'radio',
    category: 'healing',
    label: '📻 Bật Đài chữa lành',
    message: 'Bật đài phát thanh động viên chữa lành cho mình nghe đi.',
  ),
];

class ChatCatalogEntry {
  const ChatCatalogEntry({
    required this.personaId,
    required this.variant,
    required this.intent,
    required this.turnIndex,
    required this.emotionTag,
    required this.text,
    required this.asset,
    required this.durationMs,
    this.suggestedActionType,
    this.suggestedActionLabel,
  });

  final String personaId;
  final String variant;
  final String intent;
  final int turnIndex;
  final String emotionTag;
  final String text;
  final String asset;
  final int durationMs;
  final String? suggestedActionType;
  final String? suggestedActionLabel;

  factory ChatCatalogEntry.fromJson(Map<String, dynamic> json) {
    return ChatCatalogEntry(
      personaId: json['personaId'] as String? ?? '',
      variant: json['variant'] as String? ?? 'default',
      intent: json['intent'] as String? ?? 'general',
      turnIndex: (json['turnIndex'] as num?)?.toInt() ?? 0,
      emotionTag: json['emotionTag'] as String? ?? 'comforting',
      text: json['text'] as String? ?? '',
      asset: json['asset'] as String? ?? '',
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
      suggestedActionType: json['suggestedActionType'] as String?,
      suggestedActionLabel: json['suggestedActionLabel'] as String?,
    );
  }
}

class ChatReply {
  const ChatReply({
    required this.text,
    required this.moodTag,
    this.suggestedActionType,
    this.suggestedActionLabel,
    this.triggerReason = 'tap_random',
    this.audioAssetPath,
    this.emotionTag = 'comforting',
  });

  final String text;
  final String moodTag;
  /// 'open_radio' | 'breathing' | 'reschedule_light' | 'focus_15'
  final String? suggestedActionType;
  final String? suggestedActionLabel;
  final String triggerReason;

  /// Exact matching pre-rendered Studio `.m4a` asset path when available so
  /// chat bubble text and spoken voice match 100% word-for-word.
  final String? audioAssetPath;

  /// Emotion cue forwarded to [PetCharacterView] for matched one-shot acting.
  final String emotionTag;
}

/// 100% local, zero-telemetry Vietnamese empathetic multi-turn conversation
/// engine supporting 19 nuanced life/emotional intents × 3 progressive turns
/// (`turn_0 -> turn_1 -> turn_2`) synced 1:1 with `chat_catalog.json`.
class LocalChatEngineService {
  static const String catalogAssetPath = 'assets/audio/voices/chat_catalog.json';
  static const List<String> allIntents = [
    'stress',
    'burnout',
    'sad',
    'loneliness',
    'self_doubt',
    'overthinking',
    'relationship',
    'anxiety_future',
    'tired',
    'procrastinate',
    'need_discipline',
    'insomnia',
    'proud',
    'small_joy',
    'morning_checkin',
    'night_reflection',
    'gratitude',
    'radio_request',
    'general',
  ];

  static final Random _rng = Random();
  static final Map<String, List<ChatCatalogEntry>> _catalogIndex = {};
  static bool _catalogLoaded = false;
  static Future<void>? _catalogLoadFuture;

  static bool get isCatalogLoaded => _catalogLoaded;
  static int get catalogEntryCount =>
      _catalogIndex.values.fold<int>(0, (sum, list) => sum + list.length);

  static Future<void> ensureCatalogLoaded() {
    if (_catalogLoaded) return Future.value();
    return _catalogLoadFuture ??= _loadCatalogAsync();
  }

  static Future<void> _loadCatalogAsync() async {
    try {
      final raw = await rootBundle.loadString(catalogAssetPath);
      loadCatalogFromJsonString(raw);
    } catch (_) {
      _tryLoadCatalogFromDiskSync();
    } finally {
      _catalogLoaded = true;
      _catalogLoadFuture = null;
    }
  }

  static void _tryLoadCatalogFromDiskSync() {
    if (_catalogIndex.isNotEmpty) return;
    try {
      final f = File(catalogAssetPath);
      if (f.existsSync()) {
        loadCatalogFromJsonString(f.readAsStringSync());
      }
    } catch (_) {}
  }

  static void loadCatalogFromJsonString(String raw) {
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final entries = decoded['entries'] as List<dynamic>? ?? const [];
    _catalogIndex.clear();
    for (final item in entries) {
      if (item is! Map) continue;
      final entry = ChatCatalogEntry.fromJson(Map<String, dynamic>.from(item));
      if (entry.personaId.isEmpty ||
          entry.intent.isEmpty ||
          entry.text.isEmpty ||
          entry.asset.isEmpty) {
        continue;
      }
      final key = '${entry.personaId}::${entry.variant}::${entry.intent}';
      _catalogIndex.putIfAbsent(key, () => <ChatCatalogEntry>[]).add(entry);
    }
    for (final list in _catalogIndex.values) {
      list.sort((a, b) => a.turnIndex.compareTo(b.turnIndex));
    }
    _catalogLoaded = true;
  }

  static List<ChatCatalogEntry> catalogEntriesFor({
    required String personaId,
    required String variant,
    required String intent,
  }) {
    if (!_catalogLoaded) _tryLoadCatalogFromDiskSync();
    final exactKey = '$personaId::$variant::$intent';
    final exact = _catalogIndex[exactKey];
    if (exact != null && exact.isNotEmpty) return exact;
    final defaultKey = '$personaId::default::$intent';
    final def = _catalogIndex[defaultKey];
    if (def != null && def.isNotEmpty) return def;
    final fallbackKey = '$personaId::cau_chu::$intent';
    final fb = _catalogIndex[fallbackKey];
    if (fb != null && fb.isNotEmpty) return fb;
    return const [];
  }

  static String detectIntent(String rawText, {String? previousIntent}) {
    final s = rawText.toLowerCase().trim();
    if (s.isEmpty) return 'general';

    bool hasAny(List<String> keys) => keys.any((k) => s.contains(k));

    // Short conversational continuation keeps the ongoing thread alive.
    if (previousIntent != null &&
        previousIntent.isNotEmpty &&
        previousIntent != 'general' &&
        previousIntent != 'radio' &&
        s.length <= 24 &&
        hasAny([
          'ừ',
          'uh',
          'uk',
          'đúng rồi',
          'đúng vậy',
          'vẫn thế',
          'vẫn vậy',
          'kể tiếp',
          'nói tiếp',
          'rồi sao',
          'tiếp đi',
          'vâng',
          'dạ',
          'thật sự',
          'chắc vậy',
        ])) {
      return previousIntent;
    }

    if (hasAny(['động viên', 'radio', 'đài', 'phát thanh', 'chữa lành'])) {
      return 'radio_request';
    }
    if (hasAny(['khó ngủ', 'mất ngủ', 'trằn trọc', 'chăn', 'nằm mãi', 'ngủ không được', 'thức khuya'])) {
      return 'insomnia';
    }
    if (hasAny(['kiệt sức', 'burnout', 'bỏ cuộc', 'trống rỗng', 'hết chịu nổi', 'rã rời hết'])) {
      return 'burnout';
    }
    if (hasAny(['tự ti', 'kém cỏi', 'thua kém', 'vô dụng', 'tệ hại', 'không giỏi', 'tự trách'])) {
      return 'self_doubt';
    }
    if (hasAny(['suy nghĩ quá nhiều', 'nghĩ nhiều', 'overthink', 'quẩn quanh', 'lo nghĩ mãi', 'ám ảnh'])) {
      return 'overthinking';
    }
    if (hasAny(['người yêu', 'tình cảm', 'gia đình', 'bố mẹ', 'bạn bè', 'cãi nhau', 'tổn thương', 'chia tay', 'bạn thân'])) {
      return 'relationship';
    }
    if (hasAny(['tương lai', 'hoang mang', 'sợ thất bại', 'mất phương hướng', 'không biết đi đâu', 'áp lực chọn'])) {
      return 'anxiety_future';
    }
    if (hasAny(['áp lực', 'stress', 'deadline', 'sếp', 'ngợp', 'quá tải', 'rối', 'nhiều việc', 'dồn'])) {
      return 'stress';
    }
    if (hasAny(['buồn', 'khóc', 'tủi', 'chán đời', 'chùng xuống', 'thất vọng', 'tệ quá'])) {
      return 'sad';
    }
    if (hasAny(['cô đơn', 'lẻ loi', 'trống trải', 'một mình', 'không ai hiểu', 'chẳng có ai'])) {
      return 'loneliness';
    }
    if (hasAny(['mệt', 'cạn pin', 'oải', 'buồn ngủ', 'đuối', 'hết sức', 'hết pin', 'đau lưng', 'mỏi mắt'])) {
      return 'tired';
    }
    if (hasAny(['nghiêm khắc', 'thúc giục', 'mắng mình', 'tập trung ngay', 'kỷ luật', 'đừng lơ là'])) {
      return 'need_discipline';
    }
    if (hasAny(['lười', 'trì hoãn', 'không muốn làm', 'chưa muốn', 'mất tập trung', 'chán làm'])) {
      return 'procrastinate';
    }
    if (hasAny(['xong rồi', 'hoàn thành', 'đạt được', 'thành công', 'đỉnh', 'tự hào', 'khoe'])) {
      return 'proud';
    }
    if (hasAny(['niềm vui nhỏ', 'trời đẹp', 'món ngon', 'vui quá', 'dễ thương', 'hạnh phúc', 'tuyệt vời'])) {
      return 'small_joy';
    }
    if (hasAny(['chào buổi sáng', 'buổi sáng', 'dậy rồi', 'bắt đầu ngày mới'])) {
      return 'morning_checkin';
    }
    if (hasAny(['tổng kết', 'cuối ngày', 'tối muộn', 'nhìn lại hôm nay', 'hôm nay thế nào'])) {
      return 'night_reflection';
    }
    if (hasAny(['cảm ơn', 'thanks', 'ấm lòng', 'iu', 'yêu', 'thương', 'tốt quá'])) {
      return 'gratitude';
    }
    if (hasAny(['chào', 'hello', 'hi ', 'ê ', 'ơi'])) {
      return 'morning_checkin';
    }
    return 'general';
  }

  static String _emotionTagForIntent(String intent) {
    return switch (intent) {
      'proud' || 'small_joy' || 'morning_checkin' || 'gratitude' => 'happy',
      'need_discipline' => 'strict',
      'procrastinate' => 'procrastinate',
      'radio_request' => 'radio',
      _ => 'comforting',
    };
  }

  static String? _defaultActionType(String intent) {
    return switch (intent) {
      'stress' || 'burnout' => 'reschedule_light',
      'overthinking' || 'anxiety_future' => 'breathing',
      'procrastinate' || 'need_discipline' => 'focus_15',
      'sad' ||
      'loneliness' ||
      'self_doubt' ||
      'relationship' ||
      'tired' ||
      'insomnia' ||
      'proud' ||
      'night_reflection' ||
      'radio_request' ||
      'general' =>
        'open_radio',
      _ => null,
    };
  }

  static String? _defaultActionLabel(String intent) {
    return switch (intent) {
      'stress' || 'burnout' => 'Dời 2 việc nhẹ sang mai',
      'overthinking' || 'anxiety_future' => 'Thở dịu 4-7-8 (1 phút)',
      'procrastinate' || 'need_discipline' => 'Khởi động tập trung 15p',
      'insomnia' => 'Mở Đài Đêm Khuya 26s',
      'proud' => 'Nghe Đài chúc mừng 24s',
      'tired' => 'Nghe Đài nạp pin 22s',
      'radio_request' => 'Phát Đài chữa lành ngay',
      'sad' || 'loneliness' || 'self_doubt' || 'relationship' => 'Nghe Đài chữa lành 26s',
      'night_reflection' || 'general' => 'Nghe 1 số Đài nhẹ nhàng',
      _ => null,
    };
  }

  static ChatReply generateReply({
    required String userText,
    required String personaId,
    required PersonaAddressing addr,
    required int pendingCount,
    List<String> recentCompanionReplies = const [],
    String? studioPersonaId,
    String? preferredVariant,
    bool useCustomPronouns = false,
    String? previousIntent,
  }) {
    final intent = detectIntent(userText, previousIntent: previousIntent);
    final effectiveStudioId = studioPersonaId ?? personaId;
    final effectiveVariant = preferredVariant ??
        VoiceClipRegistryFallback.variantFor(effectiveStudioId, addr);

    // Priority 1: Exact 1:1 pre-rendered Studio chat entry (100% text == audio!).
    if (!useCustomPronouns) {
      final catalogEntries = catalogEntriesFor(
        personaId: effectiveStudioId,
        variant: effectiveVariant,
        intent: intent,
      );
      if (catalogEntries.isNotEmpty) {
        final chosen = _pickProgressiveEntry(
          entries: catalogEntries,
          recentCompanionReplies: recentCompanionReplies,
        );
        return ChatReply(
          text: chosen.text,
          moodTag: intent,
          suggestedActionType:
              chosen.suggestedActionType ?? _defaultActionType(intent),
          suggestedActionLabel:
              chosen.suggestedActionLabel ?? _defaultActionLabel(intent),
          triggerReason: 'chat_$intent',
          audioAssetPath: chosen.asset,
          emotionTag: chosen.emotionTag.isNotEmpty
              ? chosen.emotionTag
              : _emotionTagForIntent(intent),
        );
      }
    }

    // Priority 2: Dynamic pronoun-interpolated fallback (e.g. custom pronouns
    // or pure ONNX dynamic voice).
    final candidates = _buildDynamicCandidates(
      intent: intent,
      personaId: personaId,
      g: addr.greetingCall,
      u: addr.userPronoun,
      c: addr.companionPronoun,
      pendingCount: pendingCount,
      userText: userText,
    );

    final fresh = candidates
        .where((r) => !recentCompanionReplies.take(4).contains(r.text))
        .toList();
    final pool = fresh.isNotEmpty ? fresh : candidates;
    final chosen = pool[_rng.nextInt(pool.length)];
    return ChatReply(
      text: chosen.text,
      moodTag: intent,
      suggestedActionType: chosen.suggestedActionType,
      suggestedActionLabel: chosen.suggestedActionLabel,
      triggerReason: 'chat_$intent',
      emotionTag: chosen.emotionTag,
    );
  }

  static ChatCatalogEntry _pickProgressiveEntry({
    required List<ChatCatalogEntry> entries,
    required List<String> recentCompanionReplies,
  }) {
    final recentSet = recentCompanionReplies.take(12).toSet();
    final seenCount = entries.where((e) => recentSet.contains(e.text)).length;

    // Prefer the next unvisited turn sequentially: turn_0 -> turn_1 -> turn_2!
    for (final entry in entries) {
      if (!recentSet.contains(entry.text)) {
        return entry;
      }
    }
    // If all 3 turns were already seen recently, advance by rotating away from
    // the most recent match.
    final lastIdx = entries.indexWhere(
      (e) => recentCompanionReplies.isNotEmpty && e.text == recentCompanionReplies.first,
    );
    if (lastIdx >= 0) {
      return entries[(lastIdx + 1) % entries.length];
    }
    return entries[seenCount % entries.length];
  }

  static List<ChatReply> _buildDynamicCandidates({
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
    final emotion = _emotionTagForIntent(intent);
    final actionType = _defaultActionType(intent);
    final actionLabel = _defaultActionLabel(intent);
    final snippet = userText.trim().length > 42
        ? '${userText.trim().substring(0, 42)}...'
        : userText.trim();

    if (isCeo) {
      return [
        ChatReply(
          text:
              'Anh nghe rồi — "$snippet". Hôm nay em cứ thả lỏng đi, không cần tự ép mình gồng hết mọi thứ một mình. Nghe anh nói: chọn đúng một bước nhỏ nhất trước, còn lại để anh lo cùng em.',
          moodTag: intent,
          suggestedActionType: actionType,
          suggestedActionLabel: actionLabel,
          emotionTag: emotion,
        ),
        ChatReply(
          text:
              'Vẫn chưa nhẹ lòng hơn à em? Lại đây, tạm gác công việc xuống năm phút đi. Hít thở thật sâu rồi nói anh nghe điều gì đang làm em nặng đầu nhất.',
          moodTag: intent,
          suggestedActionType: actionType,
          suggestedActionLabel: actionLabel,
          emotionTag: emotion,
        ),
        ChatReply(
          text:
              'Tốt lắm, cứ bình tĩnh từng nhịp một thôi em. Mệt thì nghỉ, cần thì gọi anh — anh luôn đứng sau lưng em.',
          moodTag: intent,
          suggestedActionType: actionType,
          suggestedActionLabel: actionLabel,
          emotionTag: emotion,
        ),
      ];
    }

    if (isButler) {
      return [
        ChatReply(
          text:
              'Thưa $g, $c đã lắng nghe trọn vẹn điều $u chia sẻ rồi ạ. Xin $u cho phép bản thân chậm lại một nhịp, hít thở thật đều và bớt tự trách mình nhé.',
          moodTag: intent,
          suggestedActionType: actionType,
          suggestedActionLabel: actionLabel,
          emotionTag: emotion,
        ),
        ChatReply(
          text:
              'Mọi nút thắt rồi cũng có cách tháo gỡ ạ, thưa $g. Hôm nay $u còn $pendingCount việc, hay mình tạm gác bớt việc phụ để giữ gìn sức khỏe trước nhé?',
          moodTag: intent,
          suggestedActionType: actionType,
          suggestedActionLabel: actionLabel,
          emotionTag: emotion,
        ),
        ChatReply(
          text:
              '$c vẫn luôn túc trực nơi đây sẵn sàng nghe $g tâm sự bất cứ lúc nào ạ. Chúc lòng $u sớm dịu lại và bình an.',
          moodTag: intent,
          suggestedActionType: actionType,
          suggestedActionLabel: actionLabel,
          emotionTag: emotion,
        ),
      ];
    }

    return [
      ChatReply(
        text:
            '$c thương $g quá... nghe điều $u vừa kể mà $c muốn ôm $u một cái thật ấm. Không sao đâu, những cảm xúc này đều rất thật và xứng đáng được lắng nghe.',
        moodTag: intent,
        suggestedActionType: actionType,
        suggestedActionLabel: actionLabel,
        emotionTag: emotion,
      ),
      ChatReply(
        text:
            'Cảm ơn $g vì đã tin tưởng mở lòng cùng $c thay vì giữ kín một mình. Khi mọi thứ hơi rối, mình cứ gỡ từng sợi nhỏ một — không cần vội vàng đâu nhé.',
        moodTag: intent,
        suggestedActionType: actionType,
        suggestedActionLabel: actionLabel,
        emotionTag: emotion,
      ),
      ChatReply(
        text:
            'Bây giờ $g thử hít một hơi thật sâu, uống một ngụm nước ấm rồi cho bản thân nghỉ vài phút nha. Có $c ở ngay đây đồng hành cùng $u nè!',
        moodTag: intent,
        suggestedActionType: actionType,
        suggestedActionLabel: actionLabel,
        emotionTag: emotion,
      ),
    ];
  }
}

class VoiceClipRegistryFallback {
  static String variantFor(String studioPersonaId, PersonaAddressing addr) {
    if (studioPersonaId == 'attentive_butler') {
      final low = addr.userPronoun.toLowerCase();
      return (low.contains('cô') || low.contains('phu nhân'))
          ? 'co_chu'
          : 'cau_chu';
    }
    if (studioPersonaId == 'cold_ceo_male') return 'anh_em';
    if (studioPersonaId == 'mochi_cat') return 'mochi_sen';
    return 'default';
  }
}
