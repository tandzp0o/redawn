import 'dart:convert';

/// Gender/category bucket used in the Pet Voice Picker UI.
enum VoiceCategory {
  female('Giọng Nữ', 'female'),
  male('Giọng Nam', 'male'),
  cute('Dễ thương / Pet', 'cute');

  const VoiceCategory(this.label, this.code);
  final String label;
  final String code;
}

/// Complete, extensible definition of a selectable voice in ReDawn.
///
/// Strict Voice Sync contract:
/// When a Pet/Character is bound to [VoiceProfile.id], EVERY greeting, reminder,
/// alarm briefing, empathy message, overlay bubble, and dynamic To-do readout
/// routes strictly through THIS voice's [studioPersonaId], [onnxPackId], and
/// [gender] — never randomly falling back to a different character's voice.
class VoiceProfile {
  const VoiceProfile({
    required this.id,
    required this.displayName,
    required this.shortName,
    required this.category,
    required this.gender,
    required this.accentTag,
    required this.description,
    required this.onnxPackId,
    required this.speechRate,
    required this.speechPitch,
    this.studioPersonaId,
    this.previewAssetPath,
    this.sfxCueOnMeow = false,
    this.isAuditionSampleOnly = false,
    this.supportsFullOfflineClips = false,
  });

  final String id;
  final String displayName;
  final String shortName;
  final VoiceCategory category;
  final String gender; // 'female' | 'male'
  final String accentTag;
  final String description;

  /// If non-null, exact/trigger-matched pre-rendered Studio `.m4a` clips live
  /// under this persona ID in `VoiceClipRegistry`.
  final String? studioPersonaId;

  /// Paired `sherpa_onnx` dynamic TTS model pack for To-do titles, dates,
  /// custom nicknames, and any unrecorded script line.
  final String onnxPackId;

  /// Optional standalone audio clip used for 1-tap preview (e.g. VoxCPM2 samples).
  final String? previewAssetPath;

  /// Fallback rate/pitch tuning for system TTS (only when user disables strict lock).
  final double speechRate;
  final double speechPitch;

  /// Enables subtle meow/purr cue before cat-styled lines.
  final bool sfxCueOnMeow;

  /// True for audition voices (e.g. VoxCPM2 1-clip samples) that aren't yet
  /// expanded into full 16+ trigger clip sets.
  final bool isAuditionSampleOnly;

  /// True when a full bundled set of Studio clips exists offline in the APK.
  final bool supportsFullOfflineClips;
}

/// Extensible configuration persisted per Pet in `UserProfiles.petCustomizationsJson`.
class PetCustomization {
  const PetCustomization({
    required this.petId,
    this.voiceId,
    this.personaId,
    this.animationStyle,
    this.customDisplayName,
    this.strictVoiceLock = true,
  });

  final String petId;
  final String? voiceId;
  final String? personaId;
  final String? animationStyle; // 'gentle' | 'bouncy' | 'poised' | 'cool' | 'cat_playful'
  final String? customDisplayName;
  final bool strictVoiceLock;

  PetCustomization copyWith({
    String? voiceId,
    String? personaId,
    String? animationStyle,
    String? customDisplayName,
    bool? strictVoiceLock,
    bool clearCustomDisplayName = false,
  }) {
    return PetCustomization(
      petId: petId,
      voiceId: voiceId ?? this.voiceId,
      personaId: personaId ?? this.personaId,
      animationStyle: animationStyle ?? this.animationStyle,
      customDisplayName: clearCustomDisplayName
          ? null
          : (customDisplayName ?? this.customDisplayName),
      strictVoiceLock: strictVoiceLock ?? this.strictVoiceLock,
    );
  }

  Map<String, dynamic> toJson() => {
        'petId': petId,
        if (voiceId != null) 'voiceId': voiceId,
        if (personaId != null) 'personaId': personaId,
        if (animationStyle != null) 'animationStyle': animationStyle,
        if (customDisplayName != null) 'customDisplayName': customDisplayName,
        'strictVoiceLock': strictVoiceLock,
      };

  factory PetCustomization.fromJson(Map<String, dynamic> json) {
    return PetCustomization(
      petId: json['petId'] as String? ?? '',
      voiceId: json['voiceId'] as String?,
      personaId: json['personaId'] as String?,
      animationStyle: json['animationStyle'] as String?,
      customDisplayName: json['customDisplayName'] as String?,
      strictVoiceLock: json['strictVoiceLock'] as bool? ?? true,
    );
  }

  static Map<String, PetCustomization> decodeMap(String raw) {
    if (raw.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final out = <String, PetCustomization>{};
      decoded.forEach((key, value) {
        if (value is Map) {
          out[key] = PetCustomization.fromJson(
            Map<String, dynamic>.from(value),
          );
        }
      });
      return out;
    } catch (_) {
      return const {};
    }
  }

  static String encodeMap(Map<String, PetCustomization> map) {
    return jsonEncode(
      map.map((k, v) => MapEntry(k, v.toJson())),
    );
  }
}

/// Complete catalog of built-in free open-source voices bundled or downloadable.
/// Designed so adding future VoxCPM2 / Kokoro / Piper voice packs only requires
/// appending an entry here.
const List<VoiceProfile> kVoiceCatalog = [
  // ── Full Studio Voices (100% locked single Studio timbre offline in APK!) ──
  VoiceProfile(
    id: 'vn_ngoc_huyen',
    displayName: 'Ngọc Huyền · Ấm áp',
    shortName: 'Ngọc Huyền',
    category: VoiceCategory.female,
    gender: 'female',
    accentTag: 'Bắc · 1 giọng Studio',
    description: 'Giọng nữ ấm áp dịu dàng, khóa cứng 1 âm sắc Studio duy nhất (15 tình huống offline).',
    studioPersonaId: 'gentle_female',
    onnxPackId: 'altotram',
    speechRate: 0.45,
    speechPitch: 1.04,
    supportsFullOfflineClips: true,
  ),
  VoiceProfile(
    id: 'vn_truc_ly',
    displayName: 'Trúc Ly · Tươi sáng',
    shortName: 'Trúc Ly',
    category: VoiceCategory.female,
    gender: 'female',
    accentTag: 'Bắc · 1 giọng Studio',
    description: 'Giọng nữ sáng hoạt bát, khóa cứng 1 âm sắc Studio duy nhất (15 tình huống offline).',
    studioPersonaId: 'cheerful_female',
    onnxPackId: 'vais1000_int8',
    speechRate: 0.51,
    speechPitch: 1.12,
    supportsFullOfflineClips: true,
  ),
  VoiceProfile(
    id: 'vn_my_duyen',
    displayName: 'Mỹ Duyên · Dễ thương',
    shortName: 'Mỹ Duyên',
    category: VoiceCategory.cute,
    gender: 'female',
    accentTag: 'Nam · 1 giọng Studio',
    description: 'Giọng nữ miền Nam đáng yêu kèm tiếng mèo nhẹ, khóa cứng 1 âm sắc Studio duy nhất.',
    studioPersonaId: 'mochi_cat',
    onnxPackId: 'vais1000_int8',
    speechRate: 0.50,
    speechPitch: 1.14,
    sfxCueOnMeow: true,
    supportsFullOfflineClips: true,
  ),
  VoiceProfile(
    id: 'vn_thien_minh',
    displayName: 'Thiện Minh · Điềm đạm',
    shortName: 'Thiện Minh',
    category: VoiceCategory.male,
    gender: 'male',
    accentTag: 'Bắc · 1 giọng Studio',
    description: 'Giọng nam lịch thiệp chuẩn mực (đủ Cậu chủ & Cô chủ), khóa cứng 1 âm sắc Studio.',
    studioPersonaId: 'attentive_butler',
    onnxPackId: 'diemdam',
    speechRate: 0.46,
    speechPitch: 0.96,
    supportsFullOfflineClips: true,
  ),
  VoiceProfile(
    id: 'vn_duc_tri',
    displayName: 'Đức Trí · Trầm sâu',
    shortName: 'Đức Trí',
    category: VoiceCategory.male,
    gender: 'male',
    accentTag: 'Nam · 1 giọng Studio',
    description: 'Giọng nam trầm khí chất, khóa cứng 1 âm sắc Studio duy nhất (đủ Đài 20s & Tâm sự).',
    studioPersonaId: 'cold_ceo_male',
    onnxPackId: 'tramvang',
    speechRate: 0.44,
    speechPitch: 0.85,
    supportsFullOfflineClips: true,
  ),
  VoiceProfile(
    id: 'vn_hai_dang',
    displayName: 'Hải Đăng · Nam ấm áp',
    shortName: 'Hải Đăng',
    category: VoiceCategory.male,
    gender: 'male',
    accentTag: 'Bắc · 1 giọng Studio',
    description: 'Giọng nam trẻ ôn nhu kiểu học trưởng, đủ bộ Radio 20–30s & Tâm sự offline.',
    studioPersonaId: 'cozy_senior',
    onnxPackId: 'diemdam',
    speechRate: 0.46,
    speechPitch: 0.95,
    supportsFullOfflineClips: true,
  ),
  VoiceProfile(
    id: 'vn_quang_son',
    displayName: 'Quang Sơn · Nam năng động',
    shortName: 'Quang Sơn',
    category: VoiceCategory.male,
    gender: 'male',
    accentTag: 'Trung · 1 giọng Studio',
    description: 'Giọng nam miền Trung tươi trẻ thân thiện, đủ bộ Radio 20–30s & Tâm sự offline.',
    studioPersonaId: 'sunny_junior',
    onnxPackId: 'diemdam',
    speechRate: 0.49,
    speechPitch: 1.00,
    supportsFullOfflineClips: true,
  ),
  VoiceProfile(
    id: 'vn_ngoc_tran',
    displayName: 'Ngọc Trân · Nữ sâu lắng',
    shortName: 'Ngọc Trân',
    category: VoiceCategory.female,
    gender: 'female',
    accentTag: 'Trung · 1 giọng Studio',
    description: 'Giọng nữ miền Trung dịu dàng yên bình, hợp đọc sách & Đài chữa lành.',
    studioPersonaId: 'book_girl',
    onnxPackId: 'altotram',
    speechRate: 0.45,
    speechPitch: 1.03,
    supportsFullOfflineClips: true,
  ),
  VoiceProfile(
    id: 'vn_thuc_doan',
    displayName: 'Thục Đoan · Nữ êm ái',
    shortName: 'Thục Đoan',
    category: VoiceCategory.cute,
    gender: 'female',
    accentTag: 'Nam · 1 giọng Studio',
    description: 'Giọng nữ miền Nam kể chuyện êm tai ấm áp, đủ bộ Radio 20–30s & Tâm sự offline.',
    studioPersonaId: 'tea_maid',
    onnxPackId: 'vais1000_int8',
    speechRate: 0.46,
    speechPitch: 1.06,
    supportsFullOfflineClips: true,
  ),

  // ── Pure On-Device Neural ONNX Voices (Uniform timbre for ALL text!) ──────
  VoiceProfile(
    id: 'onnx_altotram',
    displayName: 'Altotram · Nữ trầm (ONNX)',
    shortName: 'Altotram',
    category: VoiceCategory.female,
    gender: 'female',
    accentTag: 'ONNX · 61 MB',
    description: 'Đọc đồng nhất 100% mọi câu (kể cả To-do & tên riêng) bằng 1 giọng nữ trầm ấm.',
    onnxPackId: 'altotram',
    speechRate: 0.45,
    speechPitch: 1.0,
  ),
  VoiceProfile(
    id: 'onnx_vais1000',
    displayName: 'VAIS-1000 · Nữ sáng (ONNX)',
    shortName: 'VAIS-1000',
    category: VoiceCategory.female,
    gender: 'female',
    accentTag: 'ONNX · 21 MB',
    description: 'Nhẹ gọn, đọc đồng nhất 100% mọi câu bằng 1 giọng nữ trẻ sáng rõ chữ.',
    onnxPackId: 'vais1000_int8',
    speechRate: 0.49,
    speechPitch: 1.06,
  ),
  VoiceProfile(
    id: 'onnx_diemdam',
    displayName: 'Điềm Đạm · Nam ấm (ONNX)',
    shortName: 'Điềm Đạm',
    category: VoiceCategory.male,
    gender: 'male',
    accentTag: 'ONNX · 61 MB',
    description: 'Đọc đồng nhất 100% mọi câu bằng 1 giọng nam điềm đạm, rõ nét.',
    onnxPackId: 'diemdam',
    speechRate: 0.46,
    speechPitch: 0.96,
  ),
  VoiceProfile(
    id: 'onnx_tramvang',
    displayName: 'Trầm Vang · Nam sâu (ONNX)',
    shortName: 'Trầm Vang',
    category: VoiceCategory.male,
    gender: 'male',
    accentTag: 'ONNX · 61 MB',
    description: 'Đọc đồng nhất 100% mọi câu bằng 1 giọng nam trầm vang đầy uy lực.',
    onnxPackId: 'tramvang',
    speechRate: 0.44,
    speechPitch: 0.86,
  ),

  // ── VoxCPM2 Audition Female Petite Voices (Can preview & bookmark per Pet) ─
  VoiceProfile(
    id: 'voxcpm_01_soft',
    displayName: 'VoxCPM 01 · Nhỏ nhắn dịu',
    shortName: 'VoxCPM 01',
    category: VoiceCategory.cute,
    gender: 'female',
    accentTag: '48 kHz · Mẫu thử',
    description: 'Nữ nhỏ nhắn dịu ngọt chậm rãi (đọc động ghép tạm Altotram khi chờ xuất full bộ).',
    onnxPackId: 'altotram',
    previewAssetPath: 'assets/audio/voices/voxcpm2_samples/01_soft_cute_neutral_take1.m4a',
    speechRate: 0.44,
    speechPitch: 1.06,
    isAuditionSampleOnly: true,
  ),
  VoiceProfile(
    id: 'voxcpm_02_sweet',
    displayName: 'VoxCPM 02 · Ngọt Đông Á',
    shortName: 'VoxCPM 02',
    category: VoiceCategory.cute,
    gender: 'female',
    accentTag: '48 kHz · Mẫu thử',
    description: 'Nhỏ nhắn ngọt ngào hơi airy dễ thương (đọc động ghép tạm VAIS khi chờ xuất full bộ).',
    onnxPackId: 'vais1000_int8',
    previewAssetPath: 'assets/audio/voices/voxcpm2_samples/02_sweet_bright_douyin_take1.m4a',
    speechRate: 0.47,
    speechPitch: 1.12,
    isAuditionSampleOnly: true,
  ),
  VoiceProfile(
    id: 'voxcpm_03_south',
    displayName: 'VoxCPM 03 · Nam ngọt ấm',
    shortName: 'VoxCPM 03',
    category: VoiceCategory.female,
    gender: 'female',
    accentTag: 'Nam · Mẫu thử',
    description: 'Miền Nam nhẹ nhàng chậm rãi thấu cảm (đọc động ghép tạm Altotram khi chờ xuất full bộ).',
    onnxPackId: 'altotram',
    previewAssetPath: 'assets/audio/voices/voxcpm2_samples/03_gentle_southern_sweet_take1.m4a',
    speechRate: 0.44,
    speechPitch: 1.05,
    isAuditionSampleOnly: true,
  ),
  VoiceProfile(
    id: 'voxcpm_04_north',
    displayName: 'VoxCPM 04 · Bắc dịu chuẩn',
    shortName: 'VoxCPM 04',
    category: VoiceCategory.female,
    gender: 'female',
    accentTag: 'Bắc · Mẫu thử',
    description: 'Miền Bắc chuẩn, nhỏ nhắn dịu ngọt tự nhiên (đọc động ghép tạm Altotram khi chờ xuất full bộ).',
    onnxPackId: 'altotram',
    previewAssetPath: 'assets/audio/voices/voxcpm2_samples/04_gentle_northern_cute_take1.m4a',
    speechRate: 0.45,
    speechPitch: 1.06,
    isAuditionSampleOnly: true,
  ),
  VoiceProfile(
    id: 'voxcpm_05_cozy',
    displayName: 'VoxCPM 05 · Ấm gần gũi',
    shortName: 'VoxCPM 05',
    category: VoiceCategory.female,
    gender: 'female',
    accentTag: '48 kHz · Mẫu thử',
    description: 'Êm dịu buổi sáng mềm mại sâu lắng (đọc động ghép tạm Altotram khi chờ xuất full bộ).',
    onnxPackId: 'altotram',
    previewAssetPath: 'assets/audio/voices/voxcpm2_samples/05_cozy_intimate_slow_take1.m4a',
    speechRate: 0.43,
    speechPitch: 1.02,
    isAuditionSampleOnly: true,
  ),
  VoiceProfile(
    id: 'voxcpm_06_playful',
    displayName: 'VoxCPM 06 · Tinh nghịch',
    shortName: 'VoxCPM 06',
    category: VoiceCategory.cute,
    gender: 'female',
    accentTag: '48 kHz · Mẫu thử',
    description: 'Dễ thương hoạt bát biểu cảm tươi (đọc động ghép tạm VAIS khi chờ xuất full bộ).',
    onnxPackId: 'vais1000_int8',
    previewAssetPath: 'assets/audio/voices/voxcpm2_samples/06_playful_adorable_take1.m4a',
    speechRate: 0.50,
    speechPitch: 1.14,
    isAuditionSampleOnly: true,
  ),
];

VoiceProfile voiceProfileById(String? id) {
  if (id != null) {
    for (final v in kVoiceCatalog) {
      if (v.id == id) return v;
    }
  }
  return kVoiceCatalog.first;
}

String defaultVoiceIdForPersona(String personaId) {
  return switch (personaId) {
    'gentle_female' => 'vn_ngoc_huyen',
    'cheerful_female' => 'vn_truc_ly',
    'attentive_butler' => 'vn_thien_minh',
    'cold_ceo_male' => 'vn_duc_tri',
    'mochi_cat' => 'vn_my_duyen',
    'cozy_senior' => 'vn_hai_dang',
    'sunny_junior' => 'vn_quang_son',
    'book_girl' => 'vn_ngoc_tran',
    'tea_maid' => 'vn_thuc_doan',
    _ => 'vn_ngoc_huyen',
  };
}

String defaultVoiceIdForPet(String petId) {
  return switch (petId) {
    'gentle_female' => 'vn_ngoc_huyen',
    'cheerful_female' => 'vn_truc_ly',
    'attentive_butler' => 'vn_thien_minh',
    'cold_ceo' => 'vn_duc_tri',
    'mochi_cat' => 'vn_my_duyen',
    'shiba_pup' => 'vn_hai_dang',
    'cream_bunny' => 'vn_thuc_doan',
    'snow_fox' => 'vn_ngoc_tran',
    'cozy_senior' => 'vn_hai_dang',
    'red_panda' => 'vn_my_duyen',
    'cloud_dragon' => 'vn_my_duyen',
    'cozy_penguin' => 'vn_quang_son',
    'tea_maid' => 'vn_thuc_doan',
    'book_girl' => 'vn_ngoc_tran',
    'sunny_junior' => 'vn_quang_son',
    _ => 'vn_ngoc_huyen',
  };
}

String defaultAnimationStyleForPet(String petId) {
  return switch (petId) {
    'gentle_female' => 'gentle',
    'cheerful_female' => 'bouncy',
    'attentive_butler' => 'poised',
    'cold_ceo' => 'cool',
    'mochi_cat' => 'cat_playful',
    'shiba_pup' => 'bouncy',
    'cream_bunny' => 'gentle',
    'snow_fox' => 'cat_playful',
    'cozy_senior' => 'poised',
    'red_panda' => 'bouncy',
    'cloud_dragon' => 'cat_playful',
    'cozy_penguin' => 'bouncy',
    'tea_maid' => 'poised',
    'book_girl' => 'gentle',
    'sunny_junior' => 'bouncy',
    _ => 'gentle',
  };
}

List<VoiceProfile> voicesForCategory(VoiceCategory category) {
  return kVoiceCatalog.where((v) => v.category == category).toList();
}

List<VoiceProfile> voicesByGender(String gender) {
  return kVoiceCatalog.where((v) => v.gender == gender).toList();
}

/// Resolves the exact effective [VoiceProfile] for the given Pet & Persona
/// honoring any saved per-Pet customization.
VoiceProfile resolveEffectiveVoice({
  required String petId,
  required String personaId,
  required Map<String, PetCustomization> customizations,
}) {
  final custom = customizations[petId];
  if (custom?.voiceId != null) {
    return voiceProfileById(custom!.voiceId);
  }
  return voiceProfileById(defaultVoiceIdForPersona(personaId));
}
