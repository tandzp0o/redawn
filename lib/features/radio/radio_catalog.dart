import 'package:redawn/features/empathy/persona_addressing.dart';

/// Built-in cozy stereo BGM tracks for ReDawn's Motivational Radio (15-30s)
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

/// A 15-30s Motivational Mini-Radio episode structured in 3 emotional beats
/// (inspired by warm daily radio broadcasts):
/// 1) Date / Moment Anchor
/// 2) Warm Heartfelt Blessing & Encouragement
/// 3) Poetic Healing Punchline
class RadioEpisode {
  const RadioEpisode({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.recommendedBgmId,
    required this.approxSeconds,
    required this.triggerKey,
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
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String recommendedBgmId;
  final int approxSeconds;
  final String triggerKey;
}

const List<RadioEpisodeSpec> kRadioEpisodeSpecs = [
  RadioEpisodeSpec(
    id: 'morning_peace',
    title: 'Đài Sáng Bình An',
    subtitle: 'Mở đầu ngày mới · Lời chúc nhẹ nhàng ~22s',
    category: 'morning',
    recommendedBgmId: 'morning_piano',
    approxSeconds: 22,
    triggerKey: 'morning_greeting',
  ),
  RadioEpisodeSpec(
    id: 'midday_breathe',
    title: 'Trạm Nghỉ Giữa Trưa',
    subtitle: 'Tạm dừng 1 nhịp · Hít thở & ăn trưa ~18s',
    category: 'midday',
    recommendedBgmId: 'morning_piano',
    approxSeconds: 18,
    triggerKey: 'tap_random',
  ),
  RadioEpisodeSpec(
    id: 'afternoon_recharge',
    title: 'Chiều Tụt Pin',
    subtitle: 'Nạp năng lượng êm ái lúc 15h–17h ~20s',
    category: 'afternoon',
    recommendedBgmId: 'sunset_guitar',
    approxSeconds: 20,
    triggerKey: 'afternoon_slump_boost',
  ),
  RadioEpisodeSpec(
    id: 'work_overwhelmed',
    title: 'Khi Áp Lực Đè Nặng',
    subtitle: 'Gỡ rối khi quá nhiều việc cùng lúc ~25s',
    category: 'stress',
    recommendedBgmId: 'rain_lofi',
    approxSeconds: 25,
    triggerKey: 'manual_mood_overwhelmed',
  ),
  RadioEpisodeSpec(
    id: 'sad_comfort',
    title: 'Những Ngày Lòng Chùng Xuống',
    subtitle: 'Lắng nghe & xoa dịu khi mệt mỏi vô cớ ~26s',
    category: 'comfort',
    recommendedBgmId: 'rain_lofi',
    approxSeconds: 26,
    triggerKey: 'manual_mood_low',
  ),
  RadioEpisodeSpec(
    id: 'milestone_celebrate',
    title: 'Khen Thưởng Chính Mình',
    subtitle: 'Ghi nhận nỗ lực dù lớn hay nhỏ ~20s',
    category: 'celebrate',
    recommendedBgmId: 'sunset_guitar',
    approxSeconds: 20,
    triggerKey: 'heavy_task_completed',
  ),
  RadioEpisodeSpec(
    id: 'late_night_sleep',
    title: 'Đài Đêm Khuya · Ngủ Ngon',
    subtitle: 'Khép lại muộn phiền trước khi chìm vào giấc ngủ ~24s',
    category: 'night',
    recommendedBgmId: 'night_musicbox',
    approxSeconds: 24,
    triggerKey: 'late_night_overtime',
  ),
  RadioEpisodeSpec(
    id: 'weekend_slow',
    title: 'Cuối Tuần Chậm Lại',
    subtitle: 'Một bản tin nhỏ dành riêng cho sự bình yên ~22s',
    category: 'weekend',
    recommendedBgmId: 'morning_piano',
    approxSeconds: 22,
    triggerKey: 'closing',
  ),
];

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
  return 'sad_comfort';
}

/// Renders a complete 15-30s Radio episode personalized with the user's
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
    'late_night_sleep' => [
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
    'morning_peace' => [
        'Chào em. Hôm nay là $dateAnchor.',
        'Cà phê anh để sẵn rồi. Đừng vội lao đầu vào lo lắng từ sáng sớm — nghe anh nói này: em chỉ cần đi chắc từng bước, còn lại để anh chống lưng.',
        pendingNote,
        'Thành tích quan trọng, nhưng nhìn thấy em bình an và khỏe mạnh mỗi ngày mới là điều anh quan tâm nhất.',
      ],
    'work_overwhelmed' => [
        'Dừng tay lại. Nhìn anh này, em đang tự ép mình quá mức rồi đấy.',
        'Cả núi việc kia không giải quyết được trong một tiếng đâu. Chọn đúng 1 việc quan trọng nhất, những thứ lặt vặt anh cho phép em gạt sang mai.',
        'Người của anh không được phép gục ngã vì kiệt sức. Uống ngụm nước đi rồi làm từ từ thôi.',
      ],
    'late_night_sleep' => [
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
    'morning_peace' => [
        'Rừ rừ~ Chào buổi sáng $g! Hôm nay là $dateAnchor rồi đó!',
        '$c nằm cuộn tròn ở mép màn hình ước một điều cho $u nè: chúc $u hôm nay ăn ngon, làm việc nhẹ tênh, không bị ai làm phiền và tối về còn nhiều năng lượng cưng $c nữa!',
        pendingNote,
        'Meo~ Dù ngày hôm nay thế nào, chỉ cần $u bình an vui vẻ là $c mừng xù cả đuôi luôn rồi!',
      ],
    'late_night_sleep' => [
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
