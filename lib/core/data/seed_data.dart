import 'dart:convert';

class SeedPersona {
  const SeedPersona({
    required this.id,
    required this.name,
    required this.roleType,
    required this.voiceGender,
    required this.defaultUserPronoun,
    required this.defaultCompanionPronoun,
    required this.defaultPetId,
    required this.tagline,
    required this.speechRate,
    required this.speechPitch,
    required this.scripts,
  });

  final String id;
  final String name;
  final String roleType;
  final String voiceGender;
  final String defaultUserPronoun;
  final String defaultCompanionPronoun;
  final String defaultPetId;
  final String tagline;
  final double speechRate;
  final double speechPitch;
  final Map<String, List<String>> scripts;

  Map<String, dynamic> toConfigJson() => {
        'id': id,
        'name': name,
        'roleType': roleType,
        'voiceGender': voiceGender,
        'defaultUserPronoun': defaultUserPronoun,
        'defaultCompanionPronoun': defaultCompanionPronoun,
        'defaultPetId': defaultPetId,
        'tagline': tagline,
        'speechRate': speechRate,
        'speechPitch': speechPitch,
        'scripts': scripts,
      };
}

class SeedPet {
  const SeedPet({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.sprites,
  });

  final String id;
  final String name;
  final String subtitle;
  final Map<String, String> sprites;

  Map<String, dynamic> toConfigJson() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'sprites': sprites,
      };
}

class RoutinePresetBlock {
  const RoutinePresetBlock({
    required this.dayType,
    required this.blockType,
    required this.label,
    required this.startMinute,
    required this.endMinute,
    this.strictDnd = false,
  });

  final String dayType;
  final String blockType;
  final String label;
  final int startMinute;
  final int endMinute;
  final bool strictDnd;
}

const List<SeedPet> builtinPets = [
  SeedPet(
    id: 'gentle_female',
    name: 'Linh (Dịu dàng)',
    subtitle: 'Áo len kem ấm áp · Google Flow',
    sprites: {
      'idle': 'assets/pets/gentle_female/idle.png',
      'talk_small': 'assets/pets/gentle_female/talk_small.png',
      'talk_mid': 'assets/pets/gentle_female/talk_mid.png',
      'talk': 'assets/pets/gentle_female/talk.png',
      'blink': 'assets/pets/gentle_female/blink.png',
      'wave': 'assets/pets/gentle_female/wave.png',
      'wink': 'assets/pets/gentle_female/wink.png',
      'comforting': 'assets/pets/gentle_female/comforting.png',
      'happy': 'assets/pets/gentle_female/idle.png',
      'cheering': 'assets/pets/gentle_female/talk.png',
      'strict': 'assets/pets/gentle_female/comforting.png',
      'avatar': 'assets/pets/gentle_female/avatar.png',
    },
  ),
  SeedPet(
    id: 'cheerful_female',
    name: 'Na (Nhí nhảnh)',
    subtitle: 'Hoodie đào tươi vui · Google Flow',
    sprites: {
      'idle': 'assets/pets/cheerful_female/idle.png',
      'talk_small': 'assets/pets/cheerful_female/talk_small.png',
      'talk_mid': 'assets/pets/cheerful_female/talk_mid.png',
      'talk': 'assets/pets/cheerful_female/talk.png',
      'blink': 'assets/pets/cheerful_female/blink.png',
      'wave': 'assets/pets/cheerful_female/wave.png',
      'wink': 'assets/pets/cheerful_female/wink.png',
      'comforting': 'assets/pets/cheerful_female/idle.png',
      'happy': 'assets/pets/cheerful_female/idle.png',
      'cheering': 'assets/pets/cheerful_female/talk.png',
      'strict': 'assets/pets/cheerful_female/idle.png',
      'avatar': 'assets/pets/cheerful_female/avatar.png',
    },
  ),
  SeedPet(
    id: 'attentive_butler',
    name: 'Quản gia Sebastian',
    subtitle: 'Ghi-lê đen lịch thiệp · Google Flow',
    sprites: {
      'idle': 'assets/pets/attentive_butler/idle.png',
      'talk_small': 'assets/pets/attentive_butler/talk_small.png',
      'talk_mid': 'assets/pets/attentive_butler/talk_mid.png',
      'talk': 'assets/pets/attentive_butler/talk.png',
      'blink': 'assets/pets/attentive_butler/blink.png',
      'wave': 'assets/pets/attentive_butler/wave.png',
      'wink': 'assets/pets/attentive_butler/wink.png',
      'comforting': 'assets/pets/attentive_butler/idle.png',
      'happy': 'assets/pets/attentive_butler/idle.png',
      'cheering': 'assets/pets/attentive_butler/talk.png',
      'strict': 'assets/pets/attentive_butler/idle.png',
      'avatar': 'assets/pets/attentive_butler/avatar.png',
    },
  ),
  SeedPet(
    id: 'cold_ceo',
    name: 'Tổng tài Minh Triết',
    subtitle: 'Vest đen lạnh lùng · Google Flow',
    sprites: {
      'idle': 'assets/pets/cold_ceo/idle.png',
      'talk_small': 'assets/pets/cold_ceo/talk_small.png',
      'talk_mid': 'assets/pets/cold_ceo/talk_mid.png',
      'talk': 'assets/pets/cold_ceo/talk.png',
      'blink': 'assets/pets/cold_ceo/blink.png',
      'wave': 'assets/pets/cold_ceo/wave.png',
      'wink': 'assets/pets/cold_ceo/wink.png',
      'strict': 'assets/pets/cold_ceo/idle.png',
      'comforting': 'assets/pets/cold_ceo/warm.png',
      'happy': 'assets/pets/cold_ceo/warm.png',
      'cheering': 'assets/pets/cold_ceo/warm.png',
      'avatar': 'assets/pets/cold_ceo/avatar.png',
    },
  ),
  SeedPet(
    id: 'mochi_cat',
    name: 'Mèo Mochi',
    subtitle: 'Hoàng thượng khăn len · Google Flow',
    sprites: {
      'idle': 'assets/pets/mochi_cat/idle.png',
      'talk_small': 'assets/pets/mochi_cat/talk_small.png',
      'talk_mid': 'assets/pets/mochi_cat/talk_mid.png',
      'talk': 'assets/pets/mochi_cat/talk.png',
      'blink': 'assets/pets/mochi_cat/blink.png',
      'wave': 'assets/pets/mochi_cat/wave.png',
      'wink': 'assets/pets/mochi_cat/wink.png',
      'comforting': 'assets/pets/mochi_cat/idle.png',
      'happy': 'assets/pets/mochi_cat/idle.png',
      'cheering': 'assets/pets/mochi_cat/talk.png',
      'strict': 'assets/pets/mochi_cat/idle.png',
      'avatar': 'assets/pets/mochi_cat/avatar.png',
    },
  ),
  SeedPet(
    id: 'shiba_pup',
    name: 'Cún Shiba Bơ',
    subtitle: 'Khăn len sage · Google Flow',
    sprites: {
      'idle': 'assets/pets/shiba_pup/idle.png',
      'talk_small': 'assets/pets/shiba_pup/talk_small.png',
      'talk_mid': 'assets/pets/shiba_pup/talk_mid.png',
      'talk': 'assets/pets/shiba_pup/talk.png',
      'blink': 'assets/pets/shiba_pup/blink.png',
      'wave': 'assets/pets/shiba_pup/wave.png',
      'wink': 'assets/pets/shiba_pup/wink.png',
      'comforting': 'assets/pets/shiba_pup/idle.png',
      'happy': 'assets/pets/shiba_pup/talk.png',
      'cheering': 'assets/pets/shiba_pup/talk.png',
      'strict': 'assets/pets/shiba_pup/idle.png',
      'avatar': 'assets/pets/shiba_pup/avatar.png',
    },
  ),
  SeedPet(
    id: 'cream_bunny',
    name: 'Thỏ Kem Bông',
    subtitle: 'Tai cụp nơ hồng đào · Google Flow',
    sprites: {
      'idle': 'assets/pets/cream_bunny/idle.png',
      'talk_small': 'assets/pets/cream_bunny/talk_small.png',
      'talk_mid': 'assets/pets/cream_bunny/talk_mid.png',
      'talk': 'assets/pets/cream_bunny/talk.png',
      'blink': 'assets/pets/cream_bunny/blink.png',
      'wave': 'assets/pets/cream_bunny/wave.png',
      'wink': 'assets/pets/cream_bunny/wink.png',
      'comforting': 'assets/pets/cream_bunny/idle.png',
      'happy': 'assets/pets/cream_bunny/talk.png',
      'cheering': 'assets/pets/cream_bunny/talk.png',
      'strict': 'assets/pets/cream_bunny/idle.png',
      'avatar': 'assets/pets/cream_bunny/avatar.png',
    },
  ),
  SeedPet(
    id: 'snow_fox',
    name: 'Tiểu Hồ Ly Tuyết',
    subtitle: 'Chuông vàng dây đỏ · Google Flow',
    sprites: {
      'idle': 'assets/pets/snow_fox/idle.png',
      'talk_small': 'assets/pets/snow_fox/talk_small.png',
      'talk_mid': 'assets/pets/snow_fox/talk_mid.png',
      'talk': 'assets/pets/snow_fox/talk.png',
      'blink': 'assets/pets/snow_fox/blink.png',
      'wave': 'assets/pets/snow_fox/wave.png',
      'wink': 'assets/pets/snow_fox/wink.png',
      'comforting': 'assets/pets/snow_fox/idle.png',
      'happy': 'assets/pets/snow_fox/talk.png',
      'cheering': 'assets/pets/snow_fox/talk.png',
      'strict': 'assets/pets/snow_fox/idle.png',
      'avatar': 'assets/pets/snow_fox/avatar.png',
    },
  ),
  SeedPet(
    id: 'cozy_senior',
    name: 'Học trưởng Minh Khang',
    subtitle: 'Kính tròn áo len rêu · Google Flow',
    sprites: {
      'idle': 'assets/pets/cozy_senior/idle.png',
      'talk_small': 'assets/pets/cozy_senior/talk_small.png',
      'talk_mid': 'assets/pets/cozy_senior/talk_mid.png',
      'talk': 'assets/pets/cozy_senior/talk.png',
      'blink': 'assets/pets/cozy_senior/blink.png',
      'wave': 'assets/pets/cozy_senior/wave.png',
      'wink': 'assets/pets/cozy_senior/wink.png',
      'comforting': 'assets/pets/cozy_senior/idle.png',
      'happy': 'assets/pets/cozy_senior/talk.png',
      'cheering': 'assets/pets/cozy_senior/talk.png',
      'strict': 'assets/pets/cozy_senior/idle.png',
      'avatar': 'assets/pets/cozy_senior/avatar.png',
    },
  ),
  SeedPet(
    id: 'red_panda',
    name: 'Gấu Đỏ Hạt Dẻ',
    subtitle: 'Khăn len carô ấm áp · Google Flow',
    sprites: {
      'idle': 'assets/pets/red_panda/idle.png',
      'talk_small': 'assets/pets/red_panda/talk_small.png',
      'talk_mid': 'assets/pets/red_panda/talk_mid.png',
      'talk': 'assets/pets/red_panda/talk.png',
      'blink': 'assets/pets/red_panda/blink.png',
      'wave': 'assets/pets/red_panda/wave.png',
      'wink': 'assets/pets/red_panda/wink.png',
      'comforting': 'assets/pets/red_panda/idle.png',
      'happy': 'assets/pets/red_panda/talk.png',
      'cheering': 'assets/pets/red_panda/talk.png',
      'strict': 'assets/pets/red_panda/idle.png',
      'avatar': 'assets/pets/red_panda/avatar.png',
    },
  ),
  SeedPet(
    id: 'cloud_dragon',
    name: 'Bé Rồng Mây',
    subtitle: 'Rồng mini pastel cánh nhỏ · Google Flow',
    sprites: {
      'idle': 'assets/pets/cloud_dragon/idle.png',
      'talk_small': 'assets/pets/cloud_dragon/talk_small.png',
      'talk_mid': 'assets/pets/cloud_dragon/talk_mid.png',
      'talk': 'assets/pets/cloud_dragon/talk.png',
      'blink': 'assets/pets/cloud_dragon/blink.png',
      'wave': 'assets/pets/cloud_dragon/wave.png',
      'wink': 'assets/pets/cloud_dragon/wink.png',
      'comforting': 'assets/pets/cloud_dragon/idle.png',
      'happy': 'assets/pets/cloud_dragon/talk.png',
      'cheering': 'assets/pets/cloud_dragon/talk.png',
      'strict': 'assets/pets/cloud_dragon/idle.png',
      'avatar': 'assets/pets/cloud_dragon/avatar.png',
    },
  ),
  SeedPet(
    id: 'cozy_penguin',
    name: 'Cánh Cụt Pingu',
    subtitle: 'Mũ len mù tạt ấm áp · Google Flow',
    sprites: {
      'idle': 'assets/pets/cozy_penguin/idle.png',
      'talk_small': 'assets/pets/cozy_penguin/talk_small.png',
      'talk_mid': 'assets/pets/cozy_penguin/talk_mid.png',
      'talk': 'assets/pets/cozy_penguin/talk.png',
      'blink': 'assets/pets/cozy_penguin/blink.png',
      'wave': 'assets/pets/cozy_penguin/wave.png',
      'wink': 'assets/pets/cozy_penguin/wink.png',
      'comforting': 'assets/pets/cozy_penguin/idle.png',
      'happy': 'assets/pets/cozy_penguin/talk.png',
      'cheering': 'assets/pets/cozy_penguin/talk.png',
      'strict': 'assets/pets/cozy_penguin/idle.png',
      'avatar': 'assets/pets/cozy_penguin/avatar.png',
    },
  ),
  SeedPet(
    id: 'tea_maid',
    name: 'Hầu gái Yến Nhi',
    subtitle: 'Trà chiều vintage chu đáo · Google Flow',
    sprites: {
      'idle': 'assets/pets/tea_maid/idle.png',
      'talk_small': 'assets/pets/tea_maid/talk_small.png',
      'talk_mid': 'assets/pets/tea_maid/talk_mid.png',
      'talk': 'assets/pets/tea_maid/talk.png',
      'blink': 'assets/pets/tea_maid/blink.png',
      'wave': 'assets/pets/tea_maid/wave.png',
      'wink': 'assets/pets/tea_maid/wink.png',
      'comforting': 'assets/pets/tea_maid/idle.png',
      'happy': 'assets/pets/tea_maid/talk.png',
      'cheering': 'assets/pets/tea_maid/talk.png',
      'strict': 'assets/pets/tea_maid/idle.png',
      'avatar': 'assets/pets/tea_maid/avatar.png',
    },
  ),
  SeedPet(
    id: 'book_girl',
    name: 'An Nhiên (Mọt sách)',
    subtitle: 'Kính tròn cardigan tím · Google Flow',
    sprites: {
      'idle': 'assets/pets/book_girl/idle.png',
      'talk_small': 'assets/pets/book_girl/talk_small.png',
      'talk_mid': 'assets/pets/book_girl/talk_mid.png',
      'talk': 'assets/pets/book_girl/talk.png',
      'blink': 'assets/pets/book_girl/blink.png',
      'wave': 'assets/pets/book_girl/wave.png',
      'wink': 'assets/pets/book_girl/wink.png',
      'comforting': 'assets/pets/book_girl/idle.png',
      'happy': 'assets/pets/book_girl/talk.png',
      'cheering': 'assets/pets/book_girl/talk.png',
      'strict': 'assets/pets/book_girl/idle.png',
      'avatar': 'assets/pets/book_girl/avatar.png',
    },
  ),
  SeedPet(
    id: 'sunny_junior',
    name: 'Học đệ Minh Khôi',
    subtitle: 'Áo bomber mint năng động · Google Flow',
    sprites: {
      'idle': 'assets/pets/sunny_junior/idle.png',
      'talk_small': 'assets/pets/sunny_junior/talk_small.png',
      'talk_mid': 'assets/pets/sunny_junior/talk_mid.png',
      'talk': 'assets/pets/sunny_junior/talk.png',
      'blink': 'assets/pets/sunny_junior/blink.png',
      'wave': 'assets/pets/sunny_junior/wave.png',
      'wink': 'assets/pets/sunny_junior/wink.png',
      'comforting': 'assets/pets/sunny_junior/idle.png',
      'happy': 'assets/pets/sunny_junior/talk.png',
      'cheering': 'assets/pets/sunny_junior/talk.png',
      'strict': 'assets/pets/sunny_junior/idle.png',
      'avatar': 'assets/pets/sunny_junior/avatar.png',
    },
  ),
];

const List<SeedPersona> builtinPersonas = [
  SeedPersona(
    id: 'gentle_female',
    name: 'Linh — Dịu dàng',
    roleType: 'companion',
    voiceGender: 'female',
    defaultUserPronoun: 'cậu',
    defaultCompanionPronoun: 'mình',
    defaultPetId: 'gentle_female',
    tagline: 'Ấm áp, tinh tế · Xưng hô theo tuổi & giới tính của bạn',
    speechRate: 0.45,
    speechPitch: 1.05,
    scripts: {
      'morning_greeting': [
        'Chào buổi sáng {greeting_call}. Hôm nay cứ đi từng bước nhẹ nhàng thôi nhé, có {companion_pronoun} ở bên rồi.',
        'Sáng an lành nha {greeting_call}, {companion_pronoun} đã mở sẵn rèm nắng cho {user_pronoun} bắt đầu ngày mới rồi nè.',
      ],
      'closing': [
        'Cứ từng bước một thôi, {companion_pronoun} luôn ở đây lắng nghe {user_pronoun}.',
        'Chúc {greeting_call} một ngày thật êm ái và bình yên nhé.',
      ],
      'tap_random': [
        'Hít thở sâu một nhịp nào {greeting_call}, mọi chuyện rồi sẽ ổn thôi.',
        '{greeting_call} uống một ngụm nước ấm chưa? Đừng để bản thân quá sức nhé.',
        'Hôm nay {user_pronoun} còn {pending_count} việc, {companion_pronoun} cùng {user_pronoun} giải quyết từ từ nha.',
        'Nếu đầu óc hơi căng, cứ nhắm mắt nghỉ 30 giây nghe tiếng thở của chính mình nhé {greeting_call}. {companion_pronoun} ở ngay đây đợi {user_pronoun}.',
        'Không cần phải hoàn hảo mọi thứ đâu {greeting_call} ơi — chỉ cần hôm nay {user_pronoun} đối xử dịu dàng với chính mình là đủ rồi.',
        'Lúc nào muốn nghe một đoạn Đài phát thanh có nhạc êm hay tâm sự vài câu, cứ gọi {companion_pronoun} bất cứ lúc nào nhé {greeting_call}.',
      ],
      'morning_snooze_drift': [
        'Hôm nay có vẻ hơi thiếu ngủ đúng không {greeting_call}? Chọn 1 việc nhẹ nhất làm trước thôi nhé.',
        'Dậy chậm một chút cũng không sao đâu {user_pronoun}, ưu tiên giữ sức đã nè.',
      ],
      'late_night_overtime': [
        'Đã quá giờ ngủ rồi đó {greeting_call}, tạm gác lại để giữ sức cho ngày mai nhé.',
        'Khuya rồi {user_pronoun} ơi, phần còn lại để sáng mai {companion_pronoun} phụ nhắc cho.',
      ],
      'task_reschedule_pileup': [
        'Hình như mấy việc này hơi nặng đúng không {user_pronoun}? Mình chia nhỏ hoặc dời bớt sang mai cho nhẹ đầu nhé.',
      ],
      'completion_drop': [
        'Những ngày chậm lại cũng là bình thường mà {greeting_call}. Hôm nay thử làm 1 việc nhỏ 5 phút thôi nhé.',
      ],
      'comeback_after_absence': [
        'Mừng {greeting_call} quay lại. Không sao hết, hôm nay chỉ cần làm 1 việc nhỏ thôi là đủ rồi.',
      ],
      'heavy_task_completed': [
        'Giỏi lắm {greeting_call}! Việc khó nhất xong rồi, uống ngụm nước nghỉ ngơi chút nhé.',
      ],
      'all_daily_tasks_done': [
        'Tuyệt vời quá, {user_pronoun} hoàn thành hết {completed_count} việc hôm nay rồi! Nghỉ ngơi thật thoải mái nhé.',
      ],
      'end_of_workday_decompress': [
        'Gần hết giờ làm rồi đó {greeting_call}, khép lại công việc để dành thời gian cho bản thân nha.',
      ],
      'afternoon_slump_boost': [
        'Giờ này dễ buồn ngủ lắm nè, đứng dậy vươn vai một chút nhé {greeting_call}.',
        'Chiều xuống rồi {greeting_call} ơi, pin hơi tụt là chuyện bình thường lắm. Uống ngụm nước mát rồi mình gỡ nhẹ 1 việc thôi nha.',
      ],
      'manual_mood_low': [
        'Hôm nay pin hơi cạn rồi à {greeting_call}? Không sao đâu, cho phép mình làm chậm lại nhé.',
        'Thương {greeting_call} quá... hôm nay đừng ép bản thân phải mạnh mẽ nhé. Nếu muốn, mình dời bớt việc nhẹ sang mai rồi nghe một số Đài êm dịu nha.',
      ],
      'manual_mood_overwhelmed': [
        'Đừng nhìn cả núi việc một lúc nhé {greeting_call}, mình chỉ làm đúng 1 việc nhỏ ngay trước mắt thôi.',
      ],
      'manual_mood_energized': [
        'Thấy {greeting_call} tràn đầy năng lượng là {companion_pronoun} vui lắm luôn! Tiến lên nhẹ nhàng nhé.',
      ],
      'focus_done': [
        'Hết giờ tập trung rồi nè {greeting_call}! Đứng dậy vươn vai, uống ngụm nước nghỉ 5 phút nhé.',
      ],
    },
  ),
  SeedPersona(
    id: 'cheerful_female',
    name: 'Na — Nhí nhảnh',
    roleType: 'best_friend',
    voiceGender: 'female',
    defaultUserPronoun: 'cậu',
    defaultCompanionPronoun: 'tớ',
    defaultPetId: 'cheerful_female',
    tagline: 'Tươi sáng, hoạt bát · Cổ vũ nhiệt tình, trêu nhẹ vui vẻ',
    speechRate: 0.51,
    speechPitch: 1.14,
    scripts: {
      'morning_greeting': [
        'Dậy thôi {greeting_call} ơi! Nắng lên rồi, hôm nay tụi mình xử gọn hết nhé!',
        'Morning {greeting_call}! Hôm nay có {pending_count} nhiệm vụ nhỏ chờ {user_pronoun} chinh phục đó!',
      ],
      'closing': [
        'Chiến hết mình nha {greeting_call}, có {companion_pronoun} làm cổ động viên VIP phía sau nè!',
      ],
      'tap_random': [
        'Này {greeting_call}, đừng ngồi lì nữa, vươn vai một cái cho tỉnh nào~',
        'Cố lên xíu nữa thôi {user_pronoun} ơi, xong việc lát tự thưởng trà sữa nha!',
        'Ting ting! Có {companion_pronoun} ở đây tiếp năng lượng cho {user_pronoun} nè, còn {pending_count} việc nữa thôi!',
        'Khoan đã {greeting_call}! Cười một cái xem nào — hôm nay {user_pronoun} đã rất cố gắng rồi đó, đừng quên tự khen mình nha!',
        'Nếu thấy hơi bí ý tưởng thì mở phòng Tâm sự tám với {companion_pronoun} 2 phút là đầu óc sáng bừng ngay nè~',
      ],
      'morning_snooze_drift': [
        'Bấm hoãn hơi nhiều rồi nha {greeting_call}! Bật dậy vươn vai cái là tỉnh liền nè~',
      ],
      'late_night_overtime': [
        'Êy giờ này còn cày gì nữa đó {greeting_call}! Đi ngủ mau không mai lại gật gù bây giờ~',
      ],
      'task_reschedule_pileup': [
        'Dời lịch hoài là bị dồn cục đó nha {user_pronoun}! Chọn 1 cái dễ nhất xử luôn cho sướng tay đi!',
      ],
      'completion_drop': [
        'Không sao đâu nè {greeting_call}, ai cũng có hôm tụt mood hết á. Làm 1 việc tí xíu lấy đà lại nào!',
      ],
      'comeback_after_absence': [
        'Lâu lắm mới thấy mặt nha {greeting_call}! Không cần bù hết đâu, khởi động nhẹ nhàng thôi!',
      ],
      'heavy_task_completed': [
        'Đỉnh quá trời ơi {greeting_call}! Xong ca khó rồi, tự thưởng một chút gì ngon đi nha!',
      ],
      'all_daily_tasks_done': [
        'Quá xuất sắc! {greeting_call} xử gọn cả {completed_count} việc luôn rồi, tối nay quẩy nhẹ hay chill thôi!',
      ],
      'end_of_workday_decompress': [
        'Chuông tan làm reo trong lòng rồi đó! Đóng sổ lại và đi xả hơi thôi {greeting_call}!',
      ],
      'afternoon_slump_boost': [
        'Tới giờ tụt pin buổi chiều rồi phải không {user_pronoun}? Làm ngụm nước mát cái đi!',
      ],
      'manual_mood_low': [
        'Ôi cạn pin rồi hả, {companion_pronoun} gửi {greeting_call} một cái ôm nạp điện nè! Nghỉ xíu đi nha.',
      ],
      'manual_mood_overwhelmed': [
        'Khoan khoan {greeting_call}, hít vào thở ra! Đưa {companion_pronoun} giữ bớt việc cho, làm đúng 1 cái thôi!',
      ],
      'manual_mood_energized': [
        'Năng lượng đỉnh cao thế này thì hôm nay bất khả chiến bại rồi {greeting_call} ơi!',
      ],
      'focus_done': [
        'Ding dong! Hết phiên tập trung rồi {greeting_call} ơi, nghỉ mắt 5 phút nào~',
      ],
    },
  ),
  SeedPersona(
    id: 'attentive_butler',
    name: 'Quản gia Sebastian',
    roleType: 'butler',
    voiceGender: 'male',
    defaultUserPronoun: 'Cậu chủ',
    defaultCompanionPronoun: 'tôi',
    defaultPetId: 'attentive_butler',
    tagline: 'Quản gia hoàng gia · Gọi Cậu chủ / Cô chủ / Ngài tùy hồ sơ',
    speechRate: 0.46,
    speechPitch: 0.94,
    scripts: {
      'morning_greeting': [
        'Kính chào buổi sáng {greeting_call}. Trà ấm và lịch trình {pending_count} hạng mục hôm nay {companion_pronoun} đã chuẩn bị chu toàn rồi ạ.',
        'Chào buổi sáng {greeting_call}. Chúc {user_pronoun} một ngày mới thật thuận lợi và thanh thản ạ.',
      ],
      'closing': [
        '{companion_pronoun} luôn túc trực bất cứ khi nào {user_pronoun} cần phân phó ạ.',
      ],
      'tap_random': [
        'Thưa {greeting_call}, hiện còn {pending_count} hạng mục trong sổ tay. {user_pronoun} có muốn {companion_pronoun} sắp xếp lại thứ tự ưu tiên không ạ?',
        'Thưa {user_pronoun}, xin phép nhắc nhẹ {greeting_call} nghỉ mắt ít phút và dùng chút nước ấm để giữ sự minh mẫn ạ.',
        'Mọi việc vẫn đang trong tầm kiểm soát của {companion_pronoun}. Mời {user_pronoun} cứ thong thả giải quyết từng đầu việc ạ.',
        'Thưa {greeting_call}, nếu tâm trí đang nặng nề, {companion_pronoun} đã chuẩn bị sẵn Đài phát thanh và phòng Tâm sự yên tĩnh mời {user_pronoun} ghé qua ạ.',
        'Xin {greeting_call} hãy nhớ rằng nghỉ ngơi đúng lúc cũng là một phần của sự kỷ luật tinh tế ạ.',
      ],
      'morning_snooze_drift': [
        'Có vẻ {greeting_call} chưa thật sự đủ giấc. {companion_pronoun} xin phép gợi ý dời bớt việc phụ sang buổi chiều ạ.',
      ],
      'late_night_overtime': [
        'Thưa {greeting_call}, đã quá giờ nghỉ ngơi theo lịch rồi ạ. {companion_pronoun} xin phép thu dọn bàn làm việc và dời phần còn lại sang ngày mai.',
      ],
      'task_reschedule_pileup': [
        'Thưa {user_pronoun}, một số đầu việc đang bị hoãn nhiều lần. Xin phép {greeting_call} cân nhắc chia nhỏ để bớt áp lực ạ.',
      ],
      'completion_drop': [
        'Nhịp độ đôi khi chậm lại là điều tự nhiên. Xin mời {greeting_call} khởi đầu từ một việc thật nhẹ nhàng hôm nay ạ.',
      ],
      'comeback_after_absence': [
        'Chào mừng {greeting_call} trở lại. Mọi thứ trong phủ đã được {companion_pronoun} giữ gọn gàng, mình bắt đầu từ tốn thôi ạ.',
      ],
      'heavy_task_completed': [
        'Xin chúc mừng {greeting_call}, hạng mục trọng yếu nhất đã hoàn tất mỹ mãn. Mời {user_pronoun} nghỉ giải lao đôi chút ạ.',
      ],
      'all_daily_tasks_done': [
        'Bẩm {greeting_call}, toàn bộ {completed_count} công việc hôm nay đã hoàn thành xuất sắc. Kính mời {user_pronoun} nghỉ ngơi ạ.',
      ],
      'end_of_workday_decompress': [
        'Đã đến giờ kết thúc công việc. Kính mong {greeting_call} tạm gác âu lo sang một bên để tận hưởng buổi tối ạ.',
      ],
      'afternoon_slump_boost': [
        'Thưa {greeting_call}, đã sang khung giờ dễ mỏi buổi chiều, mời {user_pronoun} dùng chút trà ấm để lấy lại tinh thần ạ.',
      ],
      'manual_mood_low': [
        '{companion_pronoun} đã rõ ạ. Hôm nay xin {greeting_call} ưu tiên nghỉ ngơi, mọi việc nhẹ để {companion_pronoun} dời sang ngày mai.',
      ],
      'manual_mood_overwhelmed': [
        'Xin {greeting_call} chớ bận tâm quá nhiều việc cùng lúc. Hãy giao bớt cho {companion_pronoun}, {user_pronoun} chỉ cần xử lý 1 việc ưu tiên thôi ạ.',
      ],
      'manual_mood_energized': [
        'Thật vinh hạnh khi thấy {greeting_call} đang có phong độ tuyệt vời. Chúc {user_pronoun} một ngày làm việc hanh thông ạ.',
      ],
      'focus_done': [
        'Thưa {greeting_call}, phiên tập trung đã khép lại đúng giờ. Kính mời {user_pronoun} đứng dậy thư giãn ít phút ạ.',
      ],
    },
  ),
  SeedPersona(
    id: 'cold_ceo_male',
    name: 'Tổng tài Minh Triết',
    roleType: 'ceo',
    voiceGender: 'male',
    defaultUserPronoun: 'em',
    defaultCompanionPronoun: 'anh',
    defaultPetId: 'cold_ceo',
    tagline: 'Lạnh lùng, khí chất, quyết đoán · Luôn gọi "em" – xưng "anh"',
    speechRate: 0.43,
    speechPitch: 0.78,
    scripts: {
      'morning_greeting': [
        'Chào em. Dậy rồi thì đừng lề mề nữa, hôm nay có {pending_count} việc — làm cho ra dáng người của anh.',
        'Chào em. Cà phê anh để sẵn trên bàn rồi, xem qua lịch hôm nay rồi bắt đầu đi.',
      ],
      'closing': [
        'Đừng cố quá sức. Có chuyện gì cứ nói thẳng với anh, anh giải quyết cho.',
      ],
      'tap_random': [
        'Nhìn anh làm gì? Còn {pending_count} việc đấy, tập trung vào... nhưng nhớ uống nước đi.',
        'Đừng im ỉm tự chịu một mình. Mệt thì nói một tiếng với anh.',
        'Làm việc hiệu quả không nằm ở việc cắm đầu vào màn hình. Ngẩng lên thở một hơi đi, em.',
        'Có chuyện gì làm em khó chịu thì mở phòng Tâm sự nói thẳng với anh. Anh không giỏi dỗ ngọt, nhưng đủ kiên nhẫn nghe em nói hết.',
        'Thả lỏng đôi vai xuống đi em. Không có deadline nào quan trọng bằng sức khỏe của em đâu.',
      ],
      'morning_snooze_drift': [
        'Ngủ cố thêm cũng chỉ mệt hơn thôi. Dậy đi, hôm nay chỉ cần xong đúng việc chính, phần còn lại anh lo.',
      ],
      'late_night_overtime': [
        'Chào em, khuya rồi đấy. Tắt máy ngay. Anh không cần một người thức trắng đêm rồi gục vào sáng mai.',
        'Sức khỏe của em không phải để tiêu xài kiểu đó. Ngủ đi, lệnh của anh đấy.',
      ],
      'task_reschedule_pileup': [
        'Cứ dời mãi thế không phải phong cách của chúng ta. Để anh gạt mấy việc lặt vặt sang mai, em giữ đúng 1 việc trọng tâm thôi.',
      ],
      'completion_drop': [
        'Phong độ có lúc chùng xuống là chuyện bình thường. Hôm nay làm xong 1 việc nhỏ cho anh xem, thế là đủ.',
      ],
      'comeback_after_absence': [
        'Cuối cùng em cũng chịu xuất hiện rồi à. Đừng tự trách mình nữa, lại đây bắt đầu từ việc nhẹ nhất.',
      ],
      'heavy_task_completed': [
        'Không tệ. Xem ra người của anh cũng có bản lĩnh đấy. Nghỉ tay 5 phút đi, lát anh thưởng.',
      ],
      'all_daily_tasks_done': [
        'Xong hết {completed_count} việc rồi à? Khá đấy. Đóng máy lại, tối nay anh không cho phép em làm thêm gì nữa.',
      ],
      'end_of_workday_decompress': [
        'Hết giờ rồi, còn ôm việc làm gì? Đóng lại và đi ăn tối đàng hoàng đi em.',
      ],
      'afternoon_slump_boost': [
        'Trông em sắp gục tới nơi rồi đấy. Đứng dậy đi lại 3 phút ngay, đừng để anh phải nhắc lần hai.',
      ],
      'manual_mood_low': [
        'Kiệt sức rồi thì dừng lại. Không ai bắt em phải gồng cả ngày đâu. Việc nhẹ để anh gạt hết sang mai, em chỉ cần nghỉ ngơi thôi.',
      ],
      'manual_mood_overwhelmed': [
        'Rối thì dừng lại 30 giây, nhìn anh này. Chọn đúng 1 việc quan trọng nhất, mọi thứ còn lại bỏ qua một bên đi.',
      ],
      'manual_mood_energized': [
        'Khí thế này mới đáng khen chứ. Giữ nguyên phong độ đấy nhé, em.',
      ],
      'focus_done': [
        'Hết giờ rồi, dừng tay lại ngay. Uống ngụm nước và rời mắt khỏi màn hình 5 phút cho anh.',
      ],
    },
  ),
  SeedPersona(
    id: 'mochi_cat',
    name: 'Mèo Mochi Hoàng Thượng',
    roleType: 'pet_boss',
    voiceGender: 'female',
    defaultUserPronoun: 'sen',
    defaultCompanionPronoun: 'Mochi',
    defaultPetId: 'mochi_cat',
    tagline: 'Meo~ Hơi chảnh nhưng siêu quấn · Gọi "sen" – xưng "Mochi"',
    speechRate: 0.50,
    speechPitch: 1.20,
    scripts: {
      'morning_greeting': [
        'Meo~ Chào buổi sáng {greeting_call}! Dậy mở rèm với cho {companion_pronoun} ăn sáng mau lên, hôm nay có {pending_count} việc đó!',
        'Grừ rừ~ Nắng chiếu tới râu rồi {greeting_call} ơi, dậy khởi động nhẹ nào!',
      ],
      'closing': [
        'Meo~ Cứ làm từ từ thôi {user_pronoun}, {companion_pronoun} nằm ngay mép màn hình canh cho nè.',
      ],
      'tap_random': [
        'Meo~ Chạm vào tai {companion_pronoun} hoài vậy {greeting_call}? Gãi cằm một cái rồi làm tiếp {pending_count} việc đi nào!',
        'Rừ rừ... {user_pronoun} uống nước chưa? Đừng để khô họng rồi quên cưng {companion_pronoun} nha.',
        'Này {greeting_call}, {companion_pronoun} vừa duỗi chân một cái là thấy {user_pronoun} chăm chỉ hẳn lên luôn~',
        'Meo~ Nếu hôm nay hơi mệt thì mở Đài phát thanh 20 giây nghe nhạc dịu cùng {companion_pronoun} đi {greeting_call}, rừ rừ êm lắm đó!',
        'Hoàng thượng ban chỉ: {greeting_call} phải hít thở thật sâu, thả lỏng cổ vai gáy rồi mới được làm tiếp nhé~',
      ],
      'morning_snooze_drift': [
        'Meo?! {greeting_call} bấm hoãn nữa là {companion_pronoun} nhảy lên mặt gọi dậy thật đó nha!',
      ],
      'late_night_overtime': [
        'Khuya rồi {greeting_call}! {companion_pronoun} ngồi đè lên bàn phím bây giờ đó, tắt đèn đi ngủ mau!',
      ],
      'task_reschedule_pileup': [
        'Meo~ Mấy việc này cồng kềnh quá đúng không {user_pronoun}? Đẩy bớt sang mai cho nhẹ râu đi!',
      ],
      'completion_drop': [
        'Hôm nay lười một xíu cũng không sao đâu {greeting_call}, mèo còn ngủ 16 tiếng mà! Làm 1 việc tí xíu thôi nhé.',
      ],
      'comeback_after_absence': [
        'Meo! {greeting_call} đi đâu mấy bữa nay vậy, {companion_pronoun} nhớ muốn xù lông rồi nè!',
      ],
      'heavy_task_completed': [
        'Xuất sắc quá {greeting_call} ơi! Cho {companion_pronoun} cọ đầu khen một cái nè, thưởng cho mình ly nước ngon đi!',
      ],
      'all_daily_tasks_done': [
        'Hoan hô {greeting_call}! Xử sạch {completed_count} việc rồi, tối nay nằm ườn cuộn tròn cùng {companion_pronoun} thôi!',
      ],
      'end_of_workday_decompress': [
        'Meo~ Tan ca rồi {greeting_call}! Tới giờ cưng nựng hoàng thượng và nghỉ ngơi rồi đó!',
      ],
      'afternoon_slump_boost': [
        'Ngáp dài rồi kìa {greeting_call}! Vươn vai kiểu mèo giống {companion_pronoun} cho tỉnh táo nào~',
      ],
      'manual_mood_low': [
        'Meo... pin yếu rồi hả {greeting_call}? Lại đây {companion_pronoun} phát tiếng rừ rừ sạc pin cho nè, nghỉ bớt đi nha.',
      ],
      'manual_mood_overwhelmed': [
        'Đừng cuống {greeting_call} ơi! Hít sâu cùng {companion_pronoun}, làm đúng 1 việc bé xíu thôi, còn lại tính sau!',
      ],
      'manual_mood_energized': [
        'Mắt {greeting_call} sáng rực luôn rồi kìa! Hôm nay bách phát bách trúng nha!',
      ],
      'focus_done': [
        'Meo! Hết giờ tập trung rồi {greeting_call}, tới giờ vươn vai và vuốt đầu {companion_pronoun} 5 phút nè!',
      ],
    },
  ),
];

const Map<String, List<RoutinePresetBlock>> routinePresets = {
  'office': [
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'wake',
      label: 'Thức dậy & Chuẩn bị',
      startMinute: 6 * 60 + 45,
      endMinute: 8 * 60,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'focus',
      label: 'Tập trung sáng',
      startMinute: 8 * 60 + 30,
      endMinute: 11 * 60 + 45,
      strictDnd: true,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'lunch',
      label: 'Nghỉ trưa',
      startMinute: 12 * 60,
      endMinute: 13 * 60 + 15,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'focus',
      label: 'Tập trung chiều',
      startMinute: 13 * 60 + 30,
      endMinute: 17 * 60,
      strictDnd: true,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'slump',
      label: 'Giờ dễ tụt năng lượng',
      startMinute: 15 * 60,
      endMinute: 16 * 60,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'commute_end',
      label: 'Tan làm',
      startMinute: 17 * 60 + 30,
      endMinute: 18 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'wind_down',
      label: 'Thư giãn buổi tối',
      startMinute: 20 * 60 + 30,
      endMinute: 22 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'sleep',
      label: 'Giờ đi ngủ',
      startMinute: 23 * 60,
      endMinute: 6 * 60 + 45,
      strictDnd: true,
    ),
    RoutinePresetBlock(
      dayType: 'weekend',
      blockType: 'wake',
      label: 'Thức dậy cuối tuần',
      startMinute: 8 * 60 + 30,
      endMinute: 9 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekend',
      blockType: 'wind_down',
      label: 'Thư giãn tối',
      startMinute: 21 * 60,
      endMinute: 23 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekend',
      blockType: 'sleep',
      label: 'Ngủ cuối tuần',
      startMinute: 23 * 60 + 45,
      endMinute: 8 * 60 + 30,
      strictDnd: true,
    ),
  ],
  'student': [
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'wake',
      label: 'Thức dậy đi học',
      startMinute: 7 * 60 + 15,
      endMinute: 8 * 60,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'focus',
      label: 'Giờ học sáng',
      startMinute: 8 * 60,
      endMinute: 11 * 60 + 30,
      strictDnd: true,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'lunch',
      label: 'Nghỉ trưa',
      startMinute: 11 * 60 + 45,
      endMinute: 13 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'focus',
      label: 'Giờ học chiều',
      startMinute: 14 * 60,
      endMinute: 17 * 60,
      strictDnd: true,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'slump',
      label: 'Giờ dễ buồn ngủ',
      startMinute: 15 * 60 + 30,
      endMinute: 16 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'commute_end',
      label: 'Tan học',
      startMinute: 17 * 60 + 30,
      endMinute: 18 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'wind_down',
      label: 'Thư giãn tối',
      startMinute: 21 * 60,
      endMinute: 23 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'sleep',
      label: 'Giờ đi ngủ',
      startMinute: 23 * 60 + 45,
      endMinute: 7 * 60 + 15,
      strictDnd: true,
    ),
  ],
  'freelancer': [
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'wake',
      label: 'Thức dậy',
      startMinute: 8 * 60 + 30,
      endMinute: 9 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'focus',
      label: 'Deep Work sáng',
      startMinute: 9 * 60 + 30,
      endMinute: 12 * 60,
      strictDnd: true,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'lunch',
      label: 'Nghỉ trưa',
      startMinute: 12 * 60 + 15,
      endMinute: 14 * 60,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'focus',
      label: 'Deep Work chiều',
      startMinute: 14 * 60 + 30,
      endMinute: 18 * 60,
      strictDnd: true,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'slump',
      label: 'Tụt năng lượng chiều',
      startMinute: 16 * 60,
      endMinute: 17 * 60,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'commute_end',
      label: 'Kết thúc ca',
      startMinute: 18 * 60 + 30,
      endMinute: 19 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'wind_down',
      label: 'Thư giãn tối',
      startMinute: 21 * 60 + 30,
      endMinute: 23 * 60 + 59,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'sleep',
      label: 'Giờ đi ngủ',
      startMinute: 30,
      endMinute: 8 * 60 + 30,
      strictDnd: true,
    ),
  ],
  'night_owl': [
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'wake',
      label: 'Thức dậy',
      startMinute: 13 * 60 + 30,
      endMinute: 14 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'lunch',
      label: 'Ăn tối / Nghỉ ngơi',
      startMinute: 18 * 60,
      endMinute: 19 * 60,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'focus',
      label: 'Tập trung ca đêm',
      startMinute: 20 * 60,
      endMinute: 2 * 60,
      strictDnd: true,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'slump',
      label: 'Tụt pin rạng sáng',
      startMinute: 2 * 60 + 30,
      endMinute: 3 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'commute_end',
      label: 'Kết thúc làm việc',
      startMinute: 5 * 60,
      endMinute: 5 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'wind_down',
      label: 'Thư giãn trước ngủ',
      startMinute: 5 * 60 + 30,
      endMinute: 6 * 60 + 30,
    ),
    RoutinePresetBlock(
      dayType: 'weekday',
      blockType: 'sleep',
      label: 'Giờ đi ngủ',
      startMinute: 7 * 60,
      endMinute: 13 * 60 + 30,
      strictDnd: true,
    ),
  ],
};

String encodePersonaConfig(SeedPersona p) => jsonEncode(p.toConfigJson());
String encodePetConfig(SeedPet p) => jsonEncode(p.toConfigJson());
