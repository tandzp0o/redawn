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
    subtitle: 'Áo len kem ấm áp',
    sprites: {
      'idle': 'assets/pets/gentle_female/idle.png',
      'comforting': 'assets/pets/gentle_female/comforting.png',
      'happy': 'assets/pets/gentle_female/idle.png',
      'cheering': 'assets/pets/gentle_female/idle.png',
      'strict': 'assets/pets/gentle_female/comforting.png',
    },
  ),
  SeedPet(
    id: 'cheerful_female',
    name: 'Na (Nhí nhảnh)',
    subtitle: 'Hoodie đào tươi vui',
    sprites: {
      'idle': 'assets/pets/cheerful_female/idle.png',
      'comforting': 'assets/pets/cheerful_female/idle.png',
      'happy': 'assets/pets/cheerful_female/idle.png',
      'cheering': 'assets/pets/cheerful_female/idle.png',
      'strict': 'assets/pets/cheerful_female/idle.png',
    },
  ),
  SeedPet(
    id: 'attentive_butler',
    name: 'Quản gia Sebastian',
    subtitle: 'Ghi-lê đen lịch thiệp',
    sprites: {
      'idle': 'assets/pets/attentive_butler/idle.png',
      'comforting': 'assets/pets/attentive_butler/idle.png',
      'happy': 'assets/pets/attentive_butler/idle.png',
      'cheering': 'assets/pets/attentive_butler/idle.png',
      'strict': 'assets/pets/attentive_butler/idle.png',
    },
  ),
  SeedPet(
    id: 'cold_ceo',
    name: 'Tổng tài Minh Triết',
    subtitle: 'Vest đen lạnh lùng',
    sprites: {
      'idle': 'assets/pets/cold_ceo/idle.png',
      'strict': 'assets/pets/cold_ceo/idle.png',
      'comforting': 'assets/pets/cold_ceo/warm.png',
      'happy': 'assets/pets/cold_ceo/warm.png',
      'cheering': 'assets/pets/cold_ceo/warm.png',
    },
  ),
  SeedPet(
    id: 'mochi_cat',
    name: 'Mèo Mochi',
    subtitle: 'Khăn len ấm áp',
    sprites: {
      'idle': 'assets/pets/mochi_cat/idle.png',
      'comforting': 'assets/pets/mochi_cat/idle.png',
      'happy': 'assets/pets/mochi_cat/idle.png',
      'cheering': 'assets/pets/mochi_cat/idle.png',
      'strict': 'assets/pets/mochi_cat/idle.png',
    },
  ),
];

const List<SeedPersona> builtinPersonas = [
  SeedPersona(
    id: 'gentle_female',
    name: 'Bạn đồng hành Dịu dàng',
    roleType: 'companion',
    voiceGender: 'female',
    defaultUserPronoun: 'bạn',
    defaultCompanionPronoun: 'mình',
    defaultPetId: 'gentle_female',
    tagline: 'Giọng nữ ấm áp · Thấu cảm, nhẹ nhàng, không áp lực',
    speechRate: 0.45,
    speechPitch: 1.04,
    scripts: {
      'morning_greeting': [
        'Chào buổi sáng {nickname}. Hôm nay cứ đi từng bước nhẹ nhàng thôi nhé.',
        'Sáng an lành nha {nickname}, {companion_pronoun} ở đây bắt đầu ngày mới cùng {user_pronoun}.',
      ],
      'closing': [
        'Cứ từng bước một thôi, {companion_pronoun} luôn ở đây cùng {user_pronoun}.',
        'Chúc {nickname} một ngày dịu dàng và bình an nhé.',
      ],
      'tap_random': [
        'Hít thở sâu một nhịp nào {nickname}, mọi việc rồi sẽ ổn thôi.',
        'Uống một ngụm nước ấm chưa? Nhớ đừng để mình quá sức nha {user_pronoun}.',
        'Hôm nay {user_pronoun} còn {pending_count} việc, làm từ từ từng việc một nhé.',
      ],
      'morning_snooze_drift': [
        'Hôm nay có vẻ hơi thiếu ngủ đúng không {nickname}? Chọn 1 việc nhẹ nhất làm trước thôi.',
        'Dậy chậm một chút cũng không sao đâu, ưu tiên 1 việc chính sáng nay nhé.',
      ],
      'late_night_overtime': [
        'Đã quá giờ ngủ rồi đó {nickname}, tạm gác lại để giữ sức cho ngày mai nhé.',
        'Khuya rồi {user_pronoun} ơi, phần còn lại để ngày mai {companion_pronoun} phụ nhắc nha.',
      ],
      'task_reschedule_pileup': [
        'Hình như mấy việc này hơi nặng đúng không? Mình chia nhỏ hoặc dời bớt sang mai cho nhẹ đầu nhé.',
      ],
      'completion_drop': [
        'Những ngày chậm lại cũng là bình thường mà {nickname}. Hôm nay thử làm 1 việc 5 phút thôi nhé.',
      ],
      'comeback_after_absence': [
        'Mừng {nickname} quay lại. Không sao hết, hôm nay chỉ cần làm 1 việc nhỏ thôi.',
      ],
      'heavy_task_completed': [
        'Giỏi lắm {nickname}! Việc khó nhất xong rồi, uống ngụm nước nghỉ chút đi.',
      ],
      'all_daily_tasks_done': [
        'Tuyệt vời quá, {user_pronoun} hoàn thành hết {completed_count} việc hôm nay rồi! Nghỉ ngơi thật thoải mái nhé.',
      ],
      'end_of_workday_decompress': [
        'Gần hết giờ làm rồi đó {nickname}, khép lại công việc để dành thời gian cho bản thân nhé.',
      ],
      'afternoon_slump_boost': [
        'Giờ này dễ buồn ngủ lắm nè, đứng dậy vươn vai một chút nhé {nickname}.',
      ],
      'manual_mood_low': [
        'Hôm nay pin hơi cạn rồi à {nickname}? Không sao đâu, cho phép mình làm chậm lại nhé.',
      ],
      'manual_mood_overwhelmed': [
        'Đừng nhìn cả núi việc một lúc nhé {nickname}, mình chỉ làm đúng 1 việc nhỏ ngay trước mắt thôi.',
      ],
      'manual_mood_energized': [
        'Thấy {nickname} tràn đầy năng lượng là {companion_pronoun} vui lắm luôn! Tiến lên nhẹ nhàng nhé.',
      ],
    },
  ),
  SeedPersona(
    id: 'cheerful_female',
    name: 'Bạn thân Nhí nhảnh',
    roleType: 'best_friend',
    voiceGender: 'female',
    defaultUserPronoun: 'cậu',
    defaultCompanionPronoun: 'tớ',
    defaultPetId: 'cheerful_female',
    tagline: 'Giọng nữ tươi sáng · Năng lượng tích cực, trêu nhẹ vui vẻ',
    speechRate: 0.52,
    speechPitch: 1.12,
    scripts: {
      'morning_greeting': [
        'Dậy thôi {nickname} ơi! Nắng lên rồi, hôm nay tụi mình xử gọn nhé!',
        'Morning {nickname}! Hôm nay có {pending_count} nhiệm vụ nhỏ chờ tụi mình đó!',
      ],
      'closing': [
        'Chiến hết mình nha {nickname}, có {companion_pronoun} cổ vũ phía sau nè!',
      ],
      'tap_random': [
        'Này {nickname}, đừng ngồi lì nữa, vươn vai một cái cho tỉnh nào~',
        'Cố lên xíu nữa thôi là xong rồi, lát tự thưởng trà sữa nha!',
      ],
      'morning_snooze_drift': [
        'Bấm hoãn hơi nhiều rồi nha {nickname}! Mở mắt ra cái là tỉnh liền nè~',
      ],
      'late_night_overtime': [
        'Êy giờ này còn cày gì nữa đó {nickname}! Đi ngủ mau không mai lại gật gù bây giờ~',
      ],
      'task_reschedule_pileup': [
        'Dời lịch hoài là bị dồn cục đó nha! Chọn 1 cái dễ nhất xử luôn cho sướng tay đi!',
      ],
      'completion_drop': [
        'Không sao đâu nè, ai cũng có hôm tụt mood hết á. Làm 1 việc tí xíu lấy đà lại nào!',
      ],
      'comeback_after_absence': [
        'Lâu lắm mới thấy mặt nha {nickname}! Không cần bù hết đâu, khởi động nhẹ nhàng thôi!',
      ],
      'heavy_task_completed': [
        'Đỉnh quá trời ơi! Xong ca khó rồi, tự thưởng một chút gì ngon đi nha!',
      ],
      'all_daily_tasks_done': [
        'Quá xuất sắc! Xử gọn cả {completed_count} việc luôn rồi, tối nay quẩy nhẹ hay chill thôi!',
      ],
      'end_of_workday_decompress': [
        'Chuông tan làm reo trong lòng rồi đó! Đóng sổ lại và đi xả hơi thôi {nickname}!',
      ],
      'afternoon_slump_boost': [
        'Tới giờ tụt pin buổi chiều rồi phải không? Làm ngụm nước mát cái đi!',
      ],
      'manual_mood_low': [
        'Ôi cạn pin rồi hả, gửi {nickname} một cái ôm nạp điện nè! Nghỉ xíu đi nha.',
      ],
      'manual_mood_overwhelmed': [
        'Khoan khoan, hít vào thở ra! Đưa {companion_pronoun} giữ bớt việc cho, làm 1 cái thôi!',
      ],
      'manual_mood_energized': [
        'Năng lượng đỉnh cao thế này thì hôm nay bất khả chiến bại rồi {nickname} ơi!',
      ],
    },
  ),
  SeedPersona(
    id: 'attentive_butler',
    name: 'Quản gia Tận tâm',
    roleType: 'butler',
    voiceGender: 'male',
    defaultUserPronoun: 'cậu chủ',
    defaultCompanionPronoun: 'tôi',
    defaultPetId: 'attentive_butler',
    tagline: 'Điềm đạm, lịch thiệp · Chu đáo sắp xếp mọi lịch trình',
    speechRate: 0.47,
    speechPitch: 0.96,
    scripts: {
      'morning_greeting': [
        'Chào buổi sáng {user_pronoun}. Mọi lịch trình hôm nay {companion_pronoun} đã sắp sẵn rồi ạ.',
        'Kính chào {user_pronoun} {nickname}. Chúc {user_pronoun} một ngày mới thật thuận lợi.',
      ],
      'closing': [
        '{companion_pronoun} luôn sẵn sàng hỗ trợ bất cứ khi nào {user_pronoun} cần ạ.',
      ],
      'tap_random': [
        'Thưa {user_pronoun}, hiện còn {pending_count} hạng mục trong ngày. Có cần {companion_pronoun} sắp xếp lại không ạ?',
        'Mời {user_pronoun} nghỉ mắt một chút để giữ sự minh mẫn ạ.',
      ],
      'morning_snooze_drift': [
        'Có vẻ {user_pronoun} chưa đủ giấc. {companion_pronoun} gợi ý dời bớt việc phụ sang chiều nay ạ.',
      ],
      'late_night_overtime': [
        'Thưa {user_pronoun}, đã quá giờ nghỉ ạ. {companion_pronoun} xin phép dời các việc còn lại sang mai.',
      ],
      'task_reschedule_pileup': [
        'Một số đầu việc đang bị hoãn nhiều lần. Xin phép {user_pronoun} cân nhắc chia nhỏ để bớt áp lực ạ.',
      ],
      'completion_drop': [
        'Nhịp độ đôi khi chậm lại là điều tự nhiên. Xin mời {user_pronoun} bắt đầu từ một việc nhỏ hôm nay ạ.',
      ],
      'comeback_after_absence': [
        'Chào mừng {user_pronoun} trở lại. Mọi thứ đã gọn gàng, mình bắt đầu nhẹ nhàng thôi ạ.',
      ],
      'heavy_task_completed': [
        'Xin chúc mừng {user_pronoun}, hạng mục quan trọng nhất đã hoàn tất mỹ mãn.',
      ],
      'all_daily_tasks_done': [
        'Toàn bộ {completed_count} công việc hôm nay đã hoàn thành. Kính mời {user_pronoun} nghỉ ngơi ạ.',
      ],
      'end_of_workday_decompress': [
        'Đã đến giờ kết thúc công việc. Kính mong {user_pronoun} tạm gác âu lo sang một bên ạ.',
      ],
      'afternoon_slump_boost': [
        'Đã sang khung giờ dễ mệt buổi chiều, mời {user_pronoun} dùng chút trà ấm hoặc nước lọc ạ.',
      ],
      'manual_mood_low': [
        '{companion_pronoun} đã hiểu. Hôm nay {user_pronoun} hãy ưu tiên nghỉ ngơi, việc nặng để sau ạ.',
      ],
      'manual_mood_overwhelmed': [
        'Xin {user_pronoun} đừng bận tâm quá nhiều đầu việc cùng lúc. Chỉ cần xử lý 1 việc ưu tiên nhất trước ạ.',
      ],
      'manual_mood_energized': [
        'Rất vui khi thấy {user_pronoun} đang có tinh thần tốt. Chúc mọi việc hôm nay suôn sẻ ạ.',
      ],
    },
  ),
  SeedPersona(
    id: 'cold_ceo_male',
    name: 'Tổng tài Lạnh lùng',
    roleType: 'ceo',
    voiceGender: 'male',
    defaultUserPronoun: 'em',
    defaultCompanionPronoun: 'tôi',
    defaultPetId: 'cold_ceo',
    tagline: 'Giọng trầm điềm tĩnh · Ít lời nhưng quan tâm ngầm',
    speechRate: 0.45,
    speechPitch: 0.85,
    scripts: {
      'morning_greeting': [
        'Dậy rồi à {nickname}? Đừng lề mề nữa, xem việc hôm nay rồi bắt đầu đi.',
        'Chào buổi sáng. Hôm nay có {pending_count} việc, làm cho ra dáng chút đấy.',
      ],
      'closing': [
        'Đừng cố quá sức. Có việc gì thì báo cho {companion_pronoun} biết.',
      ],
      'tap_random': [
        'Nhìn gì mà nhìn? Tập trung vào việc của {user_pronoun} đi... nhưng nhớ uống nước đấy.',
        'Còn {pending_count} việc thôi. Nếu mệt thì nói, đừng có im ỉm tự chịu.',
      ],
      'morning_snooze_drift': [
        'Ngủ cố thêm cũng mệt hơn thôi. Rửa mặt đi, nay chỉ cần xong việc chính là được.',
      ],
      'late_night_overtime': [
        'Định thức đến sáng luôn à? Tắt máy ngủ ngay. Việc còn lại để mai giải quyết.',
        'Sức khỏe của {user_pronoun} không phải để tiêu xài kiểu đó. Nghỉ đi.',
      ],
      'task_reschedule_pileup': [
        'Cứ dời mãi thế không ổn đâu. Đưa mấy việc lặt vặt sang ngày mai, tập trung đúng 1 việc thôi.',
      ],
      'completion_drop': [
        'Phong độ có lúc xuống cũng bình thường. Hôm nay làm xong 1 việc nhỏ cho {companion_pronoun} xem.',
      ],
      'comeback_after_absence': [
        'Cuối cùng cũng chịu xuất hiện rồi à {nickname}. Đừng tự trách, làm từ việc dễ nhất trước đi.',
      ],
      'heavy_task_completed': [
        'Làm tốt lắm. Biết ngay không làm khó được {user_pronoun} mà. Nghỉ 5 phút đi.',
      ],
      'all_daily_tasks_done': [
        'Xong hết {completed_count} việc rồi à? Khá đấy. Tối nay nghỉ sớm đi.',
      ],
      'end_of_workday_decompress': [
        'Hết giờ làm rồi, còn ôm máy làm gì nữa? Đóng lại và đi ăn tối đàng hoàng đi.',
      ],
      'afternoon_slump_boost': [
        'Trông {user_pronoun} sắp gục tới nơi rồi đấy. Đứng dậy đi lại 3 phút ngay.',
      ],
      'manual_mood_low': [
        'Mệt thì nghỉ, không ai bắt {user_pronoun} phải gồng cả ngày đâu. Hôm nay giảm tải đi.',
      ],
      'manual_mood_overwhelmed': [
        'Rối thì dừng lại 30 giây. Chọn đúng 1 việc quan trọng nhất, phần còn lại cứ dời đi.',
      ],
      'manual_mood_energized': [
        'Tinh thần thế này mới đáng khen chứ. Giữ nhịp độ này nhé.',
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
