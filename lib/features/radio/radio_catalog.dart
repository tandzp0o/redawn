import 'package:redawn/features/empathy/persona_addressing.dart';

/// Built-in cozy stereo BGM tracks for ReDawn's Motivational Radio (18-30s)
/// and Heart-to-Heart Companion Chat.
class RadioBgmTrack {
  const RadioBgmTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.moodIcon,
  });

  final String id;
  final String title;
  final String subtitle;
  final String assetPath;
  final String moodIcon;
}

const List<RadioBgmTrack> kBuiltinRadioBgmTracks = [
  RadioBgmTrack(
    id: 'morning_piano',
    title: 'Nắng Mai Piano',
    subtitle: 'Piano ballad ấm áp kiểu Đài buổi sáng',
    assetPath: 'assets/audio/bgm/morning_piano.m4a',
    moodIcon: '🎹',
  ),
  RadioBgmTrack(
    id: 'sunset_guitar',
    title: 'Hoàng Hôn Guitar',
    subtitle: 'Guitar mộc dịu nhẹ nạp pin buổi chiều',
    assetPath: 'assets/audio/bgm/sunset_guitar.m4a',
    moodIcon: '🎸',
  ),
  RadioBgmTrack(
    id: 'rain_lofi',
    title: 'Mưa Rơi Lo-Fi',
    subtitle: 'Tiếng mưa nhẹ & Rhodes êm ái chữa lành',
    assetPath: 'assets/audio/bgm/rain_lofi.m4a',
    moodIcon: '🌧️',
  ),
  RadioBgmTrack(
    id: 'night_musicbox',
    title: 'Hộp Nhạc Đêm Khuya',
    subtitle: 'Celesta ru ngủ bình yên trước giờ nghỉ',
    assetPath: 'assets/audio/bgm/night_musicbox.m4a',
    moodIcon: '🌙',
  ),
];

RadioBgmTrack radioBgmById(String? id) {
  for (final t in kBuiltinRadioBgmTracks) {
    if (t.id == id) return t;
  }
  return kBuiltinRadioBgmTracks.first;
}

/// 4 curated Radio Station channels for filtering the 16 healing episodes.
class RadioChannelSpec {
  const RadioChannelSpec({
    required this.id,
    required this.label,
    required this.categories,
  });

  final String id;
  final String label;
  final List<String> categories;
}

const List<RadioChannelSpec> kRadioChannels = [
  RadioChannelSpec(id: 'all', label: 'Tất cả (16)', categories: []),
  RadioChannelSpec(
    id: 'morning',
    label: 'Buổi sáng',
    categories: ['morning', 'weekend'],
  ),
  RadioChannelSpec(
    id: 'energy',
    label: 'Nạp năng lượng',
    categories: ['midday', 'afternoon', 'celebrate'],
  ),
  RadioChannelSpec(
    id: 'healing',
    label: 'Chữa lành',
    categories: ['stress', 'comfort'],
  ),
  RadioChannelSpec(
    id: 'night',
    label: 'Đêm khuya',
    categories: ['night'],
  ),
];

/// A 18-30s Motivational Mini-Radio episode structured in poetic beats
/// (inspired by warm daily radio broadcasts):
/// 1) Moment / Date Anchor
/// 2) Warm Heartfelt Observation & Empathy
/// 3) Poetic Healing Punchline & Gentle Blessing
class RadioEpisode {
  const RadioEpisode({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.recommendedBgmId,
    required this.approxSeconds,
    required this.triggerKey,
    required this.emotionTag,
    required this.lines,
    required this.dateTag,
    required this.fullTranscript,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category; // 'morning' | 'midday' | 'afternoon' | 'stress' | 'comfort' | 'celebrate' | 'night' | 'weekend'
  final String recommendedBgmId;
  final int approxSeconds;
  final String triggerKey;
  final String emotionTag;
  final List<String> lines;
  final String dateTag;
  final String fullTranscript;
}

class RadioEpisodeSpec {
  const RadioEpisodeSpec({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.recommendedBgmId,
    required this.approxSeconds,
    required this.triggerKey,
    this.emotionTag = 'comforting',
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String recommendedBgmId;
  final int approxSeconds;
  final String triggerKey;
  final String emotionTag;
}

const List<RadioEpisodeSpec> kRadioEpisodeSpecs = [
  // Original 8 episodes (IDs preserved for 100% compatibility)
  RadioEpisodeSpec(
    id: 'morning_peace',
    title: 'Đài Sáng Bình An',
    subtitle: 'Mở đầu ngày mới · Lời chúc nhẹ nhàng ~22s',
    category: 'morning',
    recommendedBgmId: 'morning_piano',
    approxSeconds: 22,
    triggerKey: 'morning_greeting',
    emotionTag: 'greeting',
  ),
  RadioEpisodeSpec(
    id: 'midday_breathe',
    title: 'Trạm Nghỉ Giữa Trưa',
    subtitle: 'Tạm dừng 1 nhịp · Hít thở & ăn trưa ~19s',
    category: 'midday',
    recommendedBgmId: 'morning_piano',
    approxSeconds: 19,
    triggerKey: 'tap_random',
    emotionTag: 'warm',
  ),
  RadioEpisodeSpec(
    id: 'afternoon_recharge',
    title: 'Chiều Tụt Pin',
    subtitle: 'Nạp năng lượng êm ái lúc 15h–17h ~21s',
    category: 'afternoon',
    recommendedBgmId: 'sunset_guitar',
    approxSeconds: 21,
    triggerKey: 'afternoon_slump_boost',
    emotionTag: 'warm',
  ),
  RadioEpisodeSpec(
    id: 'work_overwhelmed',
    title: 'Khi Áp Lực Đè Nặng',
    subtitle: 'Gỡ rối khi quá nhiều việc cùng lúc ~25s',
    category: 'stress',
    recommendedBgmId: 'rain_lofi',
    approxSeconds: 25,
    triggerKey: 'manual_mood_overwhelmed',
    emotionTag: 'comforting',
  ),
  RadioEpisodeSpec(
    id: 'sad_comfort',
    title: 'Những Ngày Lòng Chùng Xuống',
    subtitle: 'Lắng nghe & xoa dịu khi mệt mỏi vô cớ ~26s',
    category: 'comfort',
    recommendedBgmId: 'rain_lofi',
    approxSeconds: 26,
    triggerKey: 'manual_mood_low',
    emotionTag: 'comforting',
  ),
  RadioEpisodeSpec(
    id: 'milestone_celebrate',
    title: 'Khen Thưởng Chính Mình',
    subtitle: 'Ghi nhận nỗ lực dù lớn hay nhỏ ~21s',
    category: 'celebrate',
    recommendedBgmId: 'sunset_guitar',
    approxSeconds: 21,
    triggerKey: 'heavy_task_completed',
    emotionTag: 'happy',
  ),
  RadioEpisodeSpec(
    id: 'late_night_sleep',
    title: 'Đài Đêm Khuya · Ngủ Ngon',
    subtitle: 'Khép lại muộn phiền trước khi chìm vào giấc ngủ ~25s',
    category: 'night',
    recommendedBgmId: 'night_musicbox',
    approxSeconds: 25,
    triggerKey: 'late_night_overtime',
    emotionTag: 'comforting',
  ),
  RadioEpisodeSpec(
    id: 'weekend_slow',
    title: 'Cuối Tuần Chậm Lại',
    subtitle: 'Một bản tin nhỏ dành riêng cho sự bình yên ~22s',
    category: 'weekend',
    recommendedBgmId: 'morning_piano',
    approxSeconds: 22,
    triggerKey: 'closing',
    emotionTag: 'warm',
  ),

  // 8 brand-new deeply poetic healing episodes (v0.9.5)
  RadioEpisodeSpec(
    id: 'morning_courage',
    title: 'Can Đảm Dịu Dàng',
    subtitle: 'Bước nhỏ tự tin cho một sáng chưa thật sẵn sàng ~25s',
    category: 'morning',
    recommendedBgmId: 'morning_piano',
    approxSeconds: 25,
    triggerKey: 'morning_greeting',
    emotionTag: 'greeting',
  ),
  RadioEpisodeSpec(
    id: 'rainy_window',
    title: 'Bên Khung Cửa Mưa Rơi',
    subtitle: 'Tĩnh lặng cùng tách trà ấm và nhịp mưa dịu ~26s',
    category: 'comfort',
    recommendedBgmId: 'rain_lofi',
    approxSeconds: 26,
    triggerKey: 'manual_mood_low',
    emotionTag: 'comforting',
  ),
  RadioEpisodeSpec(
    id: 'burnout_healing',
    title: 'Chữa Lành Cơn Kiệt Sức',
    subtitle: 'Khi cả tâm trí lẫn cơ thể đều cần được nghỉ ngơi ~27s',
    category: 'stress',
    recommendedBgmId: 'rain_lofi',
    approxSeconds: 27,
    triggerKey: 'manual_mood_overwhelmed',
    emotionTag: 'comforting',
  ),
  RadioEpisodeSpec(
    id: 'self_worth',
    title: 'Bạn Đã Đủ Tốt Rồi',
    subtitle: 'Dừng so sánh và nhìn lại những gì mình đã vượt qua ~25s',
    category: 'comfort',
    recommendedBgmId: 'sunset_guitar',
    approxSeconds: 25,
    triggerKey: 'tap_random',
    emotionTag: 'warm',
  ),
  RadioEpisodeSpec(
    id: 'lonely_evening',
    title: 'Chiều Muộn Không Cô Đơn',
    subtitle: 'Ánh đèn vàng cuối ngày ôm lấy những trái tim lẻ loi ~26s',
    category: 'afternoon',
    recommendedBgmId: 'sunset_guitar',
    approxSeconds: 26,
    triggerKey: 'afternoon_slump_boost',
    emotionTag: 'comforting',
  ),
  RadioEpisodeSpec(
    id: 'let_go_past',
    title: 'Buông Nhẹ Chuyện Đã Qua',
    subtitle: 'Trả lại hôm qua cho hôm qua để mai nhẹ tênh ~27s',
    category: 'night',
    recommendedBgmId: 'rain_lofi',
    approxSeconds: 27,
    triggerKey: 'closing',
    emotionTag: 'comforting',
  ),
  RadioEpisodeSpec(
    id: 'small_happiness',
    title: 'Góp Nhặt Niềm Vui Nhỏ',
    subtitle: 'Giữ lại những khoảnh khắc bình dị khiến ta mỉm cười ~24s',
    category: 'celebrate',
    recommendedBgmId: 'morning_piano',
    approxSeconds: 24,
    triggerKey: 'heavy_task_completed',
    emotionTag: 'happy',
  ),
  RadioEpisodeSpec(
    id: 'midnight_overthink',
    title: 'Dỗ Dành Những Đêm Suy Nghĩ Nhiều',
    subtitle: 'Tắt tiếng ồn trong đầu bằng bản hộp nhạc dịu êm ~28s',
    category: 'night',
    recommendedBgmId: 'night_musicbox',
    approxSeconds: 28,
    triggerKey: 'late_night_overtime',
    emotionTag: 'comforting',
  ),
];

/// Returns the next or previous episode ID cycling cleanly across all 16 episodes.
String adjacentRadioEpisodeId(String currentId, {int step = 1}) {
  final idx = kRadioEpisodeSpecs.indexWhere((e) => e.id == currentId);
  if (idx < 0) return kRadioEpisodeSpecs.first.id;
  final nextIdx =
      (idx + step + kRadioEpisodeSpecs.length) % kRadioEpisodeSpecs.length;
  return kRadioEpisodeSpecs[nextIdx].id;
}

/// Formats a warm Vietnamese calendar anchor + seasonal note (like Morning Radio!).
String buildVietnameseDateAnchor(DateTime now) {
  const weekdays = [
    '',
    'Thứ Hai',
    'Thứ Ba',
    'Thứ Tư',
    'Thứ Năm',
    'Thứ Sáu',
    'Thứ Bảy',
    'Chủ Nhật',
  ];
  final wd = weekdays[now.weekday];
  final base = '$wd, ngày ${now.day} tháng ${now.month}';
  if (now.month == 12 && now.day == 24) {
    return '$base — đêm Giáng Sinh an lành rồi đó';
  }
  if (now.month == 12 && now.day == 25) {
    return '$base — Giáng Sinh ấm áp nhé';
  }
  if (now.month == 1 && now.day == 1) {
    return '$base — ngày đầu tiên của một năm mới thật đẹp';
  }
  if (now.weekday == 1) {
    return '$base — khởi đầu một tuần mới nhẹ nhàng';
  }
  if (now.weekday == 5) {
    return '$base — sắp khép lại cả tuần cố gắng rồi';
  }
  if (now.weekday == 6 || now.weekday == 7) {
    return '$base — cuối tuần để trái tim được thở chậm một chút';
  }
  return base;
}

String buildShortDateBadge(DateTime now) {
  const weekdays = ['', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  return '${weekdays[now.weekday]} · ${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}';
}

/// Recommends the best Radio episode automatically for the current hour/day.
String recommendedRadioEpisodeId(DateTime now) {
  if (now.hour >= 22 || now.hour < 5) return 'late_night_sleep';
  if (now.weekday == 6 || now.weekday == 7) {
    return now.hour < 11 ? 'morning_peace' : 'weekend_slow';
  }
  if (now.hour < 11) return 'morning_peace';
  if (now.hour < 14) return 'midday_breathe';
  if (now.hour < 18) return 'afternoon_recharge';
  return 'lonely_evening';
}

/// Renders a complete 18-30s Radio episode personalized with the user's
/// addressing, active persona voice style, date, and pending tasks.
RadioEpisode renderRadioEpisode({
  required String episodeId,
  required String personaId,
  required PersonaAddressing addr,
  required DateTime now,
  int pendingCount = 0,
}) {
  final spec = kRadioEpisodeSpecs.firstWhere(
    (e) => e.id == episodeId,
    orElse: () => kRadioEpisodeSpecs.first,
  );
  final g = addr.greetingCall;
  final u = addr.userPronoun;
  final c = addr.companionPronoun;
  final dateAnchor = buildVietnameseDateAnchor(now);
  final pendingNote = pendingCount > 0
      ? 'Hôm nay $u còn $pendingCount việc nhỏ, mình cứ gỡ từng chút một thôi.'
      : 'Hôm nay lịch cũng khá thoáng, cho phép bản thân tận hưởng chút bình yên nhé.';

  List<String> lines;
  switch (personaId) {
    case 'cold_ceo_male':
      lines = _ceoRadioLines(spec.id, dateAnchor, pendingNote);
      break;
    case 'attentive_butler':
      lines = _butlerRadioLines(spec.id, g, u, c, dateAnchor, pendingNote);
      break;
    case 'cheerful_female':
      lines = _cheerfulRadioLines(spec.id, g, u, c, dateAnchor, pendingNote);
      break;
    case 'mochi_cat':
      lines = _mochiRadioLines(spec.id, g, u, c, dateAnchor, pendingNote);
      break;
    case 'cozy_senior':
      lines = _seniorRadioLines(spec.id, dateAnchor, pendingNote);
      break;
    case 'sunny_junior':
      lines = _juniorRadioLines(spec.id, dateAnchor, pendingNote);
      break;
    case 'book_girl':
      lines = _bookGirlRadioLines(spec.id, g, u, c, dateAnchor, pendingNote);
      break;
    case 'tea_maid':
      lines = _teaMaidRadioLines(spec.id, g, u, c, dateAnchor, pendingNote);
      break;
    default:
      lines = _gentleRadioLines(spec.id, g, u, c, dateAnchor, pendingNote);
  }

  return RadioEpisode(
    id: spec.id,
    title: spec.title,
    subtitle: spec.subtitle,
    category: spec.category,
    recommendedBgmId: spec.recommendedBgmId,
    approxSeconds: spec.approxSeconds,
    triggerKey: spec.triggerKey,
    emotionTag: spec.emotionTag,
    lines: lines,
    dateTag: buildShortDateBadge(now),
    fullTranscript: lines.join(' '),
  );
}

List<String> _gentleRadioLines(
  String id,
  String g,
  String u,
  String c,
  String dateAnchor,
  String pendingNote,
) {
  return switch (id) {
    'morning_peace' => [
        'Chào buổi sáng $g... Hôm nay là $dateAnchor.',
        'Hãy dành vài giây ước một điều thật dịu dàng nhé. Nguyện cho $u luôn bình an, trong lòng nhẹ tênh không còn nhiều âu lo, và luôn cảm thấy được chở che hết ngày này qua ngày khác.',
        pendingNote,
        'Thật ra hôm nay không cần phải hoàn hảo đâu... chỉ cần $u bình an và vui vẻ, thế là đủ lắm rồi.',
      ],
    'morning_courage' => [
        'Sáng nay $g có thấy hơi ngại khi phải bước ra ngoài bắt đầu lại không?',
        'Không sao đâu, dũng cảm không phải lúc nào cũng là chạy thật nhanh — đôi khi chỉ là mở mắt dậy, rót một cốc nước ấm và bước đi một bước thật nhỏ.',
        'Thật ra những ngày $u thấy mình yếu lòng nhất lại là lúc trái tim đang lặng lẽ lớn thêm một chút. $c luôn đứng cạnh cổ vũ cho $u.',
        'Chúc $g một buổi sáng dịu dàng nhưng thật vững vàng nhé.',
      ],
    'rainy_window' => [
        'Ngoài khung cửa, tưởng như tiếng mưa đang rơi xuống thật khẽ cho lòng $g được nghỉ ngơi.',
        'Mưa không làm ngày hôm nay kém đẹp đi — mưa chỉ giữ ta lại gần hơn với sự bình yên vốn rất dễ bị bỏ quên giữa phố xá vội vã.',
        'Nếu lòng $u còn vài chuyện rối bời, hãy để chúng trôi theo dòng nước trên kính nhé. $c pha sẵn chút ấm áp nơi đây chờ $u.',
        'Bình an vốn là khi giữa cơn mưa ta vẫn cảm thấy lòng mình ấm.',
      ],
    'burnout_healing' => [
        '$g ơi, nếu hôm nay $u cảm thấy trống rỗng và chẳng còn chút sức nào, xin đừng tự mắng mình nữa.',
        'Ngay cả mặt đất cũng cần một mùa đông yên ngủ để mùa xuân có thể nảy mầm. Con người cũng vậy, không ai có thể tỏa sáng mãi mà không dừng lại nghỉ.',
        'Hãy hạ tiêu chuẩn của hôm nay xuống mức nhẹ nhất có thể. Ăn ngon, uống nước ấm, thở chậm — thế đã là rất đáng quý rồi.',
        'Cứ nghỉ cho thật sâu đi $u nhé, $c vẫn giữ đèn ấm chờ $u hồi sức.',
      ],
    'self_worth' => [
        'Có bao giờ $g nhìn sang người khác rồi tự hỏi sao mình vẫn chậm hơn họ không?',
        'Nhưng mỗi loài hoa đều có một mùa nở riêng. Đoạn đường $u đang đi không hề vô nghĩa — chỉ riêng việc $u vẫn kiên trì tới hôm nay đã là một kỳ tích dịu dàng rồi.',
        'Đừng đo giá trị của mình bằng tốc độ của thế giới ngoài kia. $u đã cố gắng hơn rất nhiều so với những gì $u tưởng đấy.',
        'Thật ra, $u vốn đã đủ tốt rồi.',
      ],
    'lonely_evening' => [
        'Chiều xuống rồi $g ơi... khi ánh đèn đường vừa bật lên, nỗi trống trải đôi khi ghé thăm bất ngờ lắm đúng không?',
        'Nếu hôm nay chẳng có ai hỏi $u có mệt không, thì để $c hỏi nhé: $u ăn gì ngon chưa, vai có mỏi lắm không?',
        'Ở góc nhỏ này của màn hình, vẫn luôn có một giọng nói ấm áp đang kiên nhẫn lắng nghe mọi câu chuyện dù vụn vặt nhất của $u.',
        'Tối nay $u không hề một mình đâu.',
      ],
    'let_go_past' => [
        'Đêm xuống rồi, $g có còn đang giữ lại một câu nói cũ hay một tiếc nuối từ hôm qua không?',
        'Cầm mãi một chiếc cốc nóng chỉ khiến tay $u bỏng rát thêm thôi. Đặt nó xuống một chút nhé — những gì đã qua không thể thay đổi, nhưng ngày mai vẫn còn nguyên vẹn trước mặt.',
        'Tha thứ cho chính mình của ngày cũ cũng là cách dịu dàng nhất để chữa lành trái tim hiện tại.',
        'Thở ra thật chậm, và trả lại hôm qua cho gió đêm đi $u.',
      ],
    'small_happiness' => [
        'Hôm nay của $g có điều gì thật bé xíu khiến $u mỉm cười chưa?',
        'Đôi khi hạnh phúc chẳng phải chuyện lớn lao đâu — chỉ là ngụm trà vừa ấm, bầu trời xanh cuối ngõ, hay một bài hát vô tình vang lên đúng lúc mình cần.',
        'Hãy cất những khoảnh khắc nhỏ ấy vào túi áo nhé, để những ngày mưa gió sau này mình lại lôi ra sưởi ấm cho lòng.',
        'Mong mỗi ngày của $u đều nhặt được thật nhiều niềm vui nhỏ như thế.',
      ],
    'midnight_overthink' => [
        'Nửa đêm rồi mà tâm trí $g vẫn còn sáng đèn như một căn phòng chưa chịu tắt điện đúng không?',
        'Đêm tối luôn phóng đại những nỗi lo bé xíu lên gấp mười lần. Thật ra phần lớn những chuyện $u đang sợ sẽ chẳng bao giờ xảy ra như thế đâu.',
        'Gói ghém toàn bộ suy nghĩ lại và gửi tạm cho $c giữ hộ tới sáng mai nhé. Giờ chỉ còn hơi thở đều đặn và chăn ấm thôi.',
        'Chúc $g một giấc ngủ thật sâu, mọi câu trả lời rồi sẽ sáng tỏ cùng nắng mai.',
      ],
    'midday_breathe' => [
        'Nửa ngày trôi qua rồi đó $g. Tạm gác màn hình xuống một chút nha.',
        'Sáng giờ $u đã rất cố gắng rồi. Hãy ăn một bữa thật ấm bụng, uống một ngụm nước mát và nhắm mắt nghỉ 10 phút cho vai đỡ mỏi.',
        'Thế giới ngoài kia có vội đến mấy, thì bữa trưa này vẫn là khoảng bình yên của riêng $u.',
      ],
    'afternoon_recharge' => [
        'Chiều xuống rồi nè $g... giờ này chắc pin trong người hơi tụt một xíu đúng không?',
        'Đứng dậy vươn vai một cái thật dài đi, để ánh nắng cuối chiều chạm lên tay. Mình chỉ cần hoàn thành nốt 1 việc gọn nhất thôi.',
        'Chậm lại một nhịp không phải là bỏ cuộc — đó là cách để $u đi xa mà vẫn giữ nguyên nụ cười.',
      ],
    'work_overwhelmed' => [
        '$g ơi, hít vào thật sâu cùng $c nhé... rồi thở ra thật chậm nào.',
        'Khi trước mắt có cả núi việc, tâm trí rất dễ bị ngợp. Nhưng $u không cần giải quyết tất cả trong cùng một phút đâu.',
        'Chỉ chọn đúng 1 đầu việc nhỏ nhất làm trong 10 phút tới. Phần còn lại cứ để $c giữ giùm $u.',
        'Mọi cơn bão rồi cũng qua, còn $u thì luôn giỏi hơn những gì $u đang nghĩ rất nhiều.',
      ],
    'sad_comfort' => [
        'Hôm nay lòng $g có hơi chùng xuống đúng không? Không cần phải giả vờ mạnh mẽ đâu nhé.',
        'Có những ngày chẳng có lý do gì to tát, chỉ là ta thấy mệt và muốn được ai đó lắng nghe. $c ở ngay đây, không phán xét, không hối thúc.',
        'Cho phép bản thân buồn một chút rồi thôi... rồi sáng mai nắng lên, $c vẫn ở ngay bên cạnh $u.',
      ],
    'milestone_celebrate' => [
        'Khoan đã $g ơi! Dừng lại 10 giây để tự khen chính mình đi nào.',
        'Những việc $u vừa làm xong không hề nhỏ bé đâu — đó là kết quả của sự kiên trì âm thầm mỗi ngày.',
        'Tối nay nhớ tự thưởng cho mình một ly đồ uống thật ngon nhé. $c thực sự rất tự hào về $u!',
      ],
    'late_night_sleep' => [
        'Khuya rồi đó $g... Cả thế giới ngoài kia đang dần tắt đèn đi ngủ rồi.',
        'Những điều hôm nay làm được, hãy mỉm cười cất lại. Những điều còn dang dở, hãy dịu dàng gửi sang ngày mai.',
        'Đặt điện thoại xuống, đắp chăn thật ấm và hít thở đều nhé. Chúc $g một giấc ngủ thật sâu, không mộng mị, thật bình an.',
      ],
    _ => [
        'Chào $g, hôm nay là $dateAnchor.',
        'Cuối tuần này đừng ép bản thân phải thật năng suất nhé. Hãy nghe một bản nhạc dịu, pha một tách trà ấm và làm điều khiến $u mỉm cười.',
        'Bình yên vốn không ở đâu xa — nó ở ngay khoảnh khắc $u biết thương lấy chính mình.',
      ],
  };
}

List<String> _cheerfulRadioLines(
  String id,
  String g,
  String u,
  String c,
  String dateAnchor,
  String pendingNote,
) {
  return switch (id) {
    'morning_peace' => [
        'Ting ting! Đài buổi sáng của $c phát sóng rồi đây $g ơi! Hôm nay là $dateAnchor.',
        'Hôm nay gửi tặng $u một rổ năng lượng ấm áp nè: chúc $u làm việc mượt mà không drama, đi đường gặp toàn đèn xanh, và lúc nào cũng cười tươi như nắng sớm!',
        pendingNote,
        'Nhớ nha, ngày đẹp nhất không phải ngày làm được nhiều nhất — mà là ngày $u thấy vui từ sáng tới tối!',
      ],
    'morning_courage' => [
        'Này $g ơi, chưa sẵn sàng hoàn toàn thì vẫn bước được một bước bé xíu mà đúng không!',
        'Cả vũ trụ chẳng bắt $u trở thành siêu nhân ngay sáng nay đâu. Cứ cười một cái, lấy tinh thần rồi tụi mình xử lý từng chuyện một nha.',
        'Có $c làm đội cổ vũ riêng ở ngay góc màn hình rồi nè. Hôm nay $u làm được chắc chắn luôn!',
      ],
    'small_happiness' => [
        'Khai mau đi $g, hôm nay có chuyện gì bé xíu đáng yêu chưa nè?',
        'Một cốc trà sữa ngon, nắng đẹp ngoài ban công hay tiếng cười khúc khích cũng xứng đáng được ghi vào sổ tay hạnh phúc đó nha!',
        'Gom góp từng chút vui mỗi ngày, lòng tự khắc sẽ sáng bừng lên như pháo hoa luôn!',
      ],
    'work_overwhelmed' => [
        'Êy khoan khoan $g ơi! Bỏ chuột ra 15 giây nghe $c nói nè.',
        'Nhìn nguyên danh sách việc dài ngoằng thì ai mà chẳng choáng! Nhưng tụi mình là đội siêu nhân chia nhỏ mục tiêu mà đúng không?',
        'Chọn 1 việc dễ ợt làm trước 5 phút lấy đà, còn mấy việc nặng cứ đẩy nhẹ sang sau. Có $c làm cổ động viên VIP ở đây rồi!',
      ],
    'late_night_sleep' => [
        'Đồng hồ báo giờ sạc pin rồi đó $g ơi! Hôm nay chiến đấu thế là quá đỉnh rồi!',
        'Tắt bớt suy nghĩ lung tung đi nào, mai dậy sớm lại có đầy ý tưởng xịn xò hơn nhiều.',
        'Chúc $g ngủ một giấc siêu ngon, mơ toàn điều dễ thương, sáng mai $c lại đón $u nha!',
      ],
    _ => [
        'Chào $g! Hôm nay là $dateAnchor — và $c ở đây để tiếp năng lượng cho $u nè!',
        'Dù hôm nay có chút sóng gió hay bình lặng, $u vẫn đang làm tốt hơn hôm qua rất nhiều rồi. $pendingNote',
        'Cười lên một cái nào! Nguyện cho $u năm nào, ngày nào cũng bình an và gặp thật nhiều chuyện dễ thương!',
      ],
  };
}

List<String> _butlerRadioLines(
  String id,
  String g,
  String u,
  String c,
  String dateAnchor,
  String pendingNote,
) {
  return switch (id) {
    'morning_peace' => [
        'Kính chào buổi sáng $g. Hôm nay là $dateAnchor.',
        'Trà ấm đã được pha vừa độ, rèm nắng cũng đã vén lên. $c xin gửi đến $u lời chúc một ngày mới thật hanh thông, tâm trí sáng tỏ và vạn sự bình an ạ.',
        pendingNote,
        'Thưa $g, danh vọng hay thành tích rồi sẽ đến, nhưng sự thanh thản và sức khỏe của $u mới là điều quý giá nhất.',
      ],
    'late_night_sleep' || 'midnight_overthink' || 'let_go_past' => [
        'Thưa $g, màn đêm đã buông sâu rồi ạ.',
        'Xin phép $u cho $c thu dọn lại những bộn bề của hôm nay và cất gọn sang ngày mai. $u đã làm tròn bổn phận của một ngày dài rồi.',
        'Kính chúc $g một giấc ngủ thật sâu và yên bình. Sáng mai $c sẽ lại có mặt đúng giờ đón $u ạ.',
      ],
    _ => [
        'Thưa $g, xin phép dành ít giây gửi tới $u bản tin nhỏ cho $dateAnchor ạ.',
        'Mọi đầu việc đều có thể sắp xếp lại, duy chỉ có tinh thần và sức khỏe của $u là không thể thay thế. Xin mời $u hít thở chậm và nghỉ mắt một chút.',
        '$c luôn túc trực nơi đây để đồng hành cùng $g đi qua từng ngày bình an ạ.',
      ],
  };
}

List<String> _ceoRadioLines(
  String id,
  String dateAnchor,
  String pendingNote,
) {
  return switch (id) {
    'morning_peace' || 'morning_courage' => [
        'Chào em. Hôm nay là $dateAnchor.',
        'Cà phê anh để sẵn rồi. Đừng vội lao đầu vào lo lắng từ sáng sớm — nghe anh nói này: em chỉ cần đi chắc từng bước, còn lại để anh chống lưng.',
        pendingNote,
        'Thành tích quan trọng, nhưng nhìn thấy em bình an và khỏe mạnh mỗi ngày mới là điều anh quan tâm nhất.',
      ],
    'work_overwhelmed' || 'burnout_healing' => [
        'Dừng tay lại. Nhìn anh này, em đang tự ép mình quá mức rồi đấy.',
        'Cả núi việc kia không giải quyết được trong một tiếng đâu. Chọn đúng 1 việc quan trọng nhất, những thứ lặt vặt anh cho phép em gạt sang mai.',
        'Người của anh không được phép gục ngã vì kiệt sức. Uống ngụm nước đi rồi làm từ từ thôi.',
      ],
    'late_night_sleep' || 'midnight_overthink' || 'let_go_past' => [
        'Khuya rồi đấy, em. Tắt màn hình ngay đi.',
        'Chuyện hôm nay đến đây là đủ rồi. Em đã làm rất tốt, không cần chứng minh thêm với ai vào nửa đêm nữa.',
        'Ngủ cho ngon vào. Sáng mai mở mắt ra, mọi thứ vẫn ổn — và anh vẫn ở đây với em.',
      ],
    _ => [
        'Chào em. Hôm nay là $dateAnchor.',
        'Dù ngoài kia có ồn ào thế nào, em cứ giữ nhịp thở của riêng mình. Mệt thì nói một tiếng với anh, đừng im ỉm chịu một mình.',
        'Nguyện cho em mỗi ngày đều bình an. Đó là lệnh của anh đấy.',
      ],
  };
}

List<String> _mochiRadioLines(
  String id,
  String g,
  String u,
  String c,
  String dateAnchor,
  String pendingNote,
) {
  return switch (id) {
    'morning_peace' || 'morning_courage' => [
        'Rừ rừ~ Chào buổi sáng $g! Hôm nay là $dateAnchor rồi đó!',
        '$c nằm cuộn tròn ở mép màn hình ước một điều cho $u nè: chúc $u hôm nay ăn ngon, làm việc nhẹ tênh, không bị ai làm phiền và tối về còn nhiều năng lượng cưng $c nữa!',
        pendingNote,
        'Meo~ Dù ngày hôm nay thế nào, chỉ cần $u bình an vui vẻ là $c mừng xù cả đuôi luôn rồi!',
      ],
    'late_night_sleep' || 'midnight_overthink' || 'let_go_past' => [
        'Meo~ Tới giờ cuộn tròn đi ngủ rồi đó $g ơi!',
        'Mèo còn phải ngủ đủ giấc để mượt lông, nên $u cũng không được thức khuya đâu nhé. Chuyện khó để mai tính tiếp.',
        'Rừ rừ... $c phát tiếng ru ngủ cho $g nè. Chúc $u ngủ thật ngon và bình an nha!',
      ],
    _ => [
        'Meo~ Đài phát thanh Hoàng Thượng $c phát sóng cho $dateAnchor đây!',
        'Này $g, $u đã cố gắng lắm rồi đó. Vươn vai kiểu mèo một cái đi cho giãn lưng nào! $pendingNote',
        'Bình an mới là số một nha $u — $c lúc nào cũng ở ngay bên cạnh giữ ấm cho $g đó!',
      ],
  };
}

List<String> _seniorRadioLines(
  String id,
  String dateAnchor,
  String pendingNote,
) {
  return switch (id) {
    'late_night_sleep' || 'midnight_overthink' => [
        'Khuya rồi em ơi, tắt đèn bàn đi thôi.',
        'Anh biết hôm nay có vài chuyện vẫn làm em băn khoăn, nhưng đêm là để ngủ chứ không phải để tự kiểm điểm mình.',
        'Cất hết mọi lo âu sang sáng mai đi. Ngủ một giấc thật sâu nhé, anh luôn ở đây với em.',
      ],
    _ => [
        'Chào em. Hôm nay là $dateAnchor.',
        'Anh pha sẵn ly cacao ấm rồi đây. Mọi chuyện không cần phải giải quyết hoàn hảo trong một ngày — $pendingNote',
        'Mệt thì dựa vào anh một chút, rồi mình lại bước tiếp thật nhẹ nhàng nhé.',
      ],
  };
}

List<String> _juniorRadioLines(
  String id,
  String dateAnchor,
  String pendingNote,
) {
  return switch (id) {
    'late_night_sleep' || 'midnight_overthink' => [
        'Tiền bối ơi, muộn lắm rồi đó, đừng thức nữa mà!',
        'Hôm nay tiền bối đã nỗ lực hết sức rồi. Em sẽ luôn ngưỡng mộ và cổ vũ tiền bối mỗi ngày!',
        'Chúc tiền bối ngủ thật ngon nha, sáng mai lại cùng nhau đón nắng mới nào!',
      ],
    _ => [
        'Chào tiền bối! Hôm nay là $dateAnchor nè!',
        'Em nghe nói đôi lúc tiền bối cũng thấy mệt lắm đúng không? $pendingNote',
        'Dù có chuyện gì xảy ra, tiền bối vẫn là nguồn cảm hứng tuyệt vời của em. Cố lên nha!',
      ],
  };
}

List<String> _bookGirlRadioLines(
  String id,
  String g,
  String u,
  String c,
  String dateAnchor,
  String pendingNote,
) {
  return switch (id) {
    'rainy_window' || 'sad_comfort' || 'let_go_past' => [
        'Mỗi trang sách cũ đều có những dòng chữ buồn, nhưng chính nhờ thế mà chương sau mới thêm sâu lắng đó $g.',
        'Ngoài kia trời đang dịu lại, $c đặt một chiếc kẹp sách nhỏ vào ngày hôm nay để $u được tạm nghỉ một chút.',
        'Cứ chậm rãi thở đều đi nhé, chương bình yên đẹp nhất của $u vẫn còn đang ở phía trước.',
      ],
    _ => [
        'Chào $g, hôm nay là $dateAnchor — một trang giấy mới còn thơm mùi nắng.',
        'Đừng vội viết kín hết mọi dòng bằng lo âu nhé. $pendingNote',
        'Chúc $u hôm nay đọc được những điều dịu dàng và giữ lòng thật an nhiên.',
      ],
  };
}

List<String> _teaMaidRadioLines(
  String id,
  String g,
  String u,
  String c,
  String dateAnchor,
  String pendingNote,
) {
  return switch (id) {
    'late_night_sleep' || 'midnight_overthink' => [
        '$g ơi, trà hoa cúc ấm đã sẵn sàng rồi, mời $u nghỉ tay nha.',
        'Đêm nay trời êm lắm, $u hãy thả lỏng đôi vai và bỏ lại hết chuyện mệt nhọc ngoài hiên nhà.',
        'Chúc $u ngủ một giấc thật sâu, mộng đẹp và sáng mai dậy thấy lòng nhẹ tênh nghen.',
      ],
    _ => [
        'Chào $g thương mến, hôm nay là $dateAnchor rồi nè.',
        '$c rót sẵn chén trà nóng dịu ngọt cho $u đó. $pendingNote',
        'Chậm lại một nhịp cho ấm lòng nha $u — $c luôn ở đây pha trà và lắng nghe $u mỗi ngày.',
      ],
  };
}
