// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Bạn'),
  );
  static const VerificationMeta _userPronounMeta = const VerificationMeta(
    'userPronoun',
  );
  @override
  late final GeneratedColumn<String> userPronoun = GeneratedColumn<String>(
    'user_pronoun',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('bạn'),
  );
  static const VerificationMeta _companionPronounMeta = const VerificationMeta(
    'companionPronoun',
  );
  @override
  late final GeneratedColumn<String> companionPronoun = GeneratedColumn<String>(
    'companion_pronoun',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('mình'),
  );
  static const VerificationMeta _userGenderMeta = const VerificationMeta(
    'userGender',
  );
  @override
  late final GeneratedColumn<String> userGender = GeneratedColumn<String>(
    'user_gender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unspecified'),
  );
  static const VerificationMeta _userAgeMeta = const VerificationMeta(
    'userAge',
  );
  @override
  late final GeneratedColumn<int> userAge = GeneratedColumn<int>(
    'user_age',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(22),
  );
  static const VerificationMeta _useCustomPronounsMeta = const VerificationMeta(
    'useCustomPronouns',
  );
  @override
  late final GeneratedColumn<bool> useCustomPronouns = GeneratedColumn<bool>(
    'use_custom_pronouns',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("use_custom_pronouns" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _chronotypeMeta = const VerificationMeta(
    'chronotype',
  );
  @override
  late final GeneratedColumn<String> chronotype = GeneratedColumn<String>(
    'chronotype',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('balanced'),
  );
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _outputModeMeta = const VerificationMeta(
    'outputMode',
  );
  @override
  late final GeneratedColumn<String> outputMode = GeneratedColumn<String>(
    'output_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('both'),
  );
  static const VerificationMeta _autoTextOnSilentMeta = const VerificationMeta(
    'autoTextOnSilent',
  );
  @override
  late final GeneratedColumn<bool> autoTextOnSilent = GeneratedColumn<bool>(
    'auto_text_on_silent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_text_on_silent" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _activeThemeIdMeta = const VerificationMeta(
    'activeThemeId',
  );
  @override
  late final GeneratedColumn<String> activeThemeId = GeneratedColumn<String>(
    'active_theme_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('warm_cream'),
  );
  static const VerificationMeta _activePersonaIdMeta = const VerificationMeta(
    'activePersonaId',
  );
  @override
  late final GeneratedColumn<String> activePersonaId = GeneratedColumn<String>(
    'active_persona_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('gentle_female'),
  );
  static const VerificationMeta _activePetIdMeta = const VerificationMeta(
    'activePetId',
  );
  @override
  late final GeneratedColumn<String> activePetId = GeneratedColumn<String>(
    'active_pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('gentle_female'),
  );
  static const VerificationMeta _petCustomizationsJsonMeta =
      const VerificationMeta('petCustomizationsJson');
  @override
  late final GeneratedColumn<String> petCustomizationsJson =
      GeneratedColumn<String>(
        'pet_customizations_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _overlayEnabledMeta = const VerificationMeta(
    'overlayEnabled',
  );
  @override
  late final GeneratedColumn<bool> overlayEnabled = GeneratedColumn<bool>(
    'overlay_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("overlay_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _overlaySizeMeta = const VerificationMeta(
    'overlaySize',
  );
  @override
  late final GeneratedColumn<double> overlaySize = GeneratedColumn<double>(
    'overlay_size',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _overlayOpacityMeta = const VerificationMeta(
    'overlayOpacity',
  );
  @override
  late final GeneratedColumn<double> overlayOpacity = GeneratedColumn<double>(
    'overlay_opacity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.92),
  );
  static const VerificationMeta _overlayEdgeSideMeta = const VerificationMeta(
    'overlayEdgeSide',
  );
  @override
  late final GeneratedColumn<String> overlayEdgeSide = GeneratedColumn<String>(
    'overlay_edge_side',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('right'),
  );
  static const VerificationMeta _overlayYRatioMeta = const VerificationMeta(
    'overlayYRatio',
  );
  @override
  late final GeneratedColumn<double> overlayYRatio = GeneratedColumn<double>(
    'overlay_y_ratio',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.45),
  );
  static const VerificationMeta _quietModeEnabledMeta = const VerificationMeta(
    'quietModeEnabled',
  );
  @override
  late final GeneratedColumn<bool> quietModeEnabled = GeneratedColumn<bool>(
    'quiet_mode_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("quiet_mode_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _signalAlarmEnabledMeta =
      const VerificationMeta('signalAlarmEnabled');
  @override
  late final GeneratedColumn<bool> signalAlarmEnabled = GeneratedColumn<bool>(
    'signal_alarm_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("signal_alarm_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _signalTodoEnabledMeta = const VerificationMeta(
    'signalTodoEnabled',
  );
  @override
  late final GeneratedColumn<bool> signalTodoEnabled = GeneratedColumn<bool>(
    'signal_todo_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("signal_todo_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _signalLateNightEnabledMeta =
      const VerificationMeta('signalLateNightEnabled');
  @override
  late final GeneratedColumn<bool> signalLateNightEnabled =
      GeneratedColumn<bool>(
        'signal_late_night_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("signal_late_night_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _signalMoodEnabledMeta = const VerificationMeta(
    'signalMoodEnabled',
  );
  @override
  late final GeneratedColumn<bool> signalMoodEnabled = GeneratedColumn<bool>(
    'signal_mood_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("signal_mood_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _radioBgmIdMeta = const VerificationMeta(
    'radioBgmId',
  );
  @override
  late final GeneratedColumn<String> radioBgmId = GeneratedColumn<String>(
    'radio_bgm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('morning_piano'),
  );
  static const VerificationMeta _customBgmPathMeta = const VerificationMeta(
    'customBgmPath',
  );
  @override
  late final GeneratedColumn<String> customBgmPath = GeneratedColumn<String>(
    'custom_bgm_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _radioBgmVolumeMeta = const VerificationMeta(
    'radioBgmVolume',
  );
  @override
  late final GeneratedColumn<double> radioBgmVolume = GeneratedColumn<double>(
    'radio_bgm_volume',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.28),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nickname,
    userPronoun,
    companionPronoun,
    userGender,
    userAge,
    useCustomPronouns,
    chronotype,
    onboardingCompleted,
    outputMode,
    autoTextOnSilent,
    activeThemeId,
    activePersonaId,
    activePetId,
    petCustomizationsJson,
    overlayEnabled,
    overlaySize,
    overlayOpacity,
    overlayEdgeSide,
    overlayYRatio,
    quietModeEnabled,
    signalAlarmEnabled,
    signalTodoEnabled,
    signalLateNightEnabled,
    signalMoodEnabled,
    radioBgmId,
    customBgmPath,
    radioBgmVolume,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    }
    if (data.containsKey('user_pronoun')) {
      context.handle(
        _userPronounMeta,
        userPronoun.isAcceptableOrUnknown(
          data['user_pronoun']!,
          _userPronounMeta,
        ),
      );
    }
    if (data.containsKey('companion_pronoun')) {
      context.handle(
        _companionPronounMeta,
        companionPronoun.isAcceptableOrUnknown(
          data['companion_pronoun']!,
          _companionPronounMeta,
        ),
      );
    }
    if (data.containsKey('user_gender')) {
      context.handle(
        _userGenderMeta,
        userGender.isAcceptableOrUnknown(data['user_gender']!, _userGenderMeta),
      );
    }
    if (data.containsKey('user_age')) {
      context.handle(
        _userAgeMeta,
        userAge.isAcceptableOrUnknown(data['user_age']!, _userAgeMeta),
      );
    }
    if (data.containsKey('use_custom_pronouns')) {
      context.handle(
        _useCustomPronounsMeta,
        useCustomPronouns.isAcceptableOrUnknown(
          data['use_custom_pronouns']!,
          _useCustomPronounsMeta,
        ),
      );
    }
    if (data.containsKey('chronotype')) {
      context.handle(
        _chronotypeMeta,
        chronotype.isAcceptableOrUnknown(data['chronotype']!, _chronotypeMeta),
      );
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('output_mode')) {
      context.handle(
        _outputModeMeta,
        outputMode.isAcceptableOrUnknown(data['output_mode']!, _outputModeMeta),
      );
    }
    if (data.containsKey('auto_text_on_silent')) {
      context.handle(
        _autoTextOnSilentMeta,
        autoTextOnSilent.isAcceptableOrUnknown(
          data['auto_text_on_silent']!,
          _autoTextOnSilentMeta,
        ),
      );
    }
    if (data.containsKey('active_theme_id')) {
      context.handle(
        _activeThemeIdMeta,
        activeThemeId.isAcceptableOrUnknown(
          data['active_theme_id']!,
          _activeThemeIdMeta,
        ),
      );
    }
    if (data.containsKey('active_persona_id')) {
      context.handle(
        _activePersonaIdMeta,
        activePersonaId.isAcceptableOrUnknown(
          data['active_persona_id']!,
          _activePersonaIdMeta,
        ),
      );
    }
    if (data.containsKey('active_pet_id')) {
      context.handle(
        _activePetIdMeta,
        activePetId.isAcceptableOrUnknown(
          data['active_pet_id']!,
          _activePetIdMeta,
        ),
      );
    }
    if (data.containsKey('pet_customizations_json')) {
      context.handle(
        _petCustomizationsJsonMeta,
        petCustomizationsJson.isAcceptableOrUnknown(
          data['pet_customizations_json']!,
          _petCustomizationsJsonMeta,
        ),
      );
    }
    if (data.containsKey('overlay_enabled')) {
      context.handle(
        _overlayEnabledMeta,
        overlayEnabled.isAcceptableOrUnknown(
          data['overlay_enabled']!,
          _overlayEnabledMeta,
        ),
      );
    }
    if (data.containsKey('overlay_size')) {
      context.handle(
        _overlaySizeMeta,
        overlaySize.isAcceptableOrUnknown(
          data['overlay_size']!,
          _overlaySizeMeta,
        ),
      );
    }
    if (data.containsKey('overlay_opacity')) {
      context.handle(
        _overlayOpacityMeta,
        overlayOpacity.isAcceptableOrUnknown(
          data['overlay_opacity']!,
          _overlayOpacityMeta,
        ),
      );
    }
    if (data.containsKey('overlay_edge_side')) {
      context.handle(
        _overlayEdgeSideMeta,
        overlayEdgeSide.isAcceptableOrUnknown(
          data['overlay_edge_side']!,
          _overlayEdgeSideMeta,
        ),
      );
    }
    if (data.containsKey('overlay_y_ratio')) {
      context.handle(
        _overlayYRatioMeta,
        overlayYRatio.isAcceptableOrUnknown(
          data['overlay_y_ratio']!,
          _overlayYRatioMeta,
        ),
      );
    }
    if (data.containsKey('quiet_mode_enabled')) {
      context.handle(
        _quietModeEnabledMeta,
        quietModeEnabled.isAcceptableOrUnknown(
          data['quiet_mode_enabled']!,
          _quietModeEnabledMeta,
        ),
      );
    }
    if (data.containsKey('signal_alarm_enabled')) {
      context.handle(
        _signalAlarmEnabledMeta,
        signalAlarmEnabled.isAcceptableOrUnknown(
          data['signal_alarm_enabled']!,
          _signalAlarmEnabledMeta,
        ),
      );
    }
    if (data.containsKey('signal_todo_enabled')) {
      context.handle(
        _signalTodoEnabledMeta,
        signalTodoEnabled.isAcceptableOrUnknown(
          data['signal_todo_enabled']!,
          _signalTodoEnabledMeta,
        ),
      );
    }
    if (data.containsKey('signal_late_night_enabled')) {
      context.handle(
        _signalLateNightEnabledMeta,
        signalLateNightEnabled.isAcceptableOrUnknown(
          data['signal_late_night_enabled']!,
          _signalLateNightEnabledMeta,
        ),
      );
    }
    if (data.containsKey('signal_mood_enabled')) {
      context.handle(
        _signalMoodEnabledMeta,
        signalMoodEnabled.isAcceptableOrUnknown(
          data['signal_mood_enabled']!,
          _signalMoodEnabledMeta,
        ),
      );
    }
    if (data.containsKey('radio_bgm_id')) {
      context.handle(
        _radioBgmIdMeta,
        radioBgmId.isAcceptableOrUnknown(
          data['radio_bgm_id']!,
          _radioBgmIdMeta,
        ),
      );
    }
    if (data.containsKey('custom_bgm_path')) {
      context.handle(
        _customBgmPathMeta,
        customBgmPath.isAcceptableOrUnknown(
          data['custom_bgm_path']!,
          _customBgmPathMeta,
        ),
      );
    }
    if (data.containsKey('radio_bgm_volume')) {
      context.handle(
        _radioBgmVolumeMeta,
        radioBgmVolume.isAcceptableOrUnknown(
          data['radio_bgm_volume']!,
          _radioBgmVolumeMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      )!,
      userPronoun: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_pronoun'],
      )!,
      companionPronoun: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}companion_pronoun'],
      )!,
      userGender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_gender'],
      )!,
      userAge: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_age'],
      )!,
      useCustomPronouns: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}use_custom_pronouns'],
      )!,
      chronotype: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chronotype'],
      )!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      outputMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}output_mode'],
      )!,
      autoTextOnSilent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_text_on_silent'],
      )!,
      activeThemeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_theme_id'],
      )!,
      activePersonaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_persona_id'],
      )!,
      activePetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_pet_id'],
      )!,
      petCustomizationsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_customizations_json'],
      )!,
      overlayEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}overlay_enabled'],
      )!,
      overlaySize: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}overlay_size'],
      )!,
      overlayOpacity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}overlay_opacity'],
      )!,
      overlayEdgeSide: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overlay_edge_side'],
      )!,
      overlayYRatio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}overlay_y_ratio'],
      )!,
      quietModeEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}quiet_mode_enabled'],
      )!,
      signalAlarmEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}signal_alarm_enabled'],
      )!,
      signalTodoEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}signal_todo_enabled'],
      )!,
      signalLateNightEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}signal_late_night_enabled'],
      )!,
      signalMoodEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}signal_mood_enabled'],
      )!,
      radioBgmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}radio_bgm_id'],
      )!,
      customBgmPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_bgm_path'],
      ),
      radioBgmVolume: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}radio_bgm_volume'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfile extends DataClass implements Insertable<UserProfile> {
  final int id;
  final String nickname;
  final String userPronoun;
  final String companionPronoun;
  final String userGender;
  final int userAge;
  final bool useCustomPronouns;
  final String chronotype;
  final bool onboardingCompleted;
  final String outputMode;
  final bool autoTextOnSilent;
  final String activeThemeId;
  final String activePersonaId;
  final String activePetId;
  final String petCustomizationsJson;
  final bool overlayEnabled;
  final double overlaySize;
  final double overlayOpacity;
  final String overlayEdgeSide;
  final double overlayYRatio;
  final bool quietModeEnabled;
  final bool signalAlarmEnabled;
  final bool signalTodoEnabled;
  final bool signalLateNightEnabled;
  final bool signalMoodEnabled;
  final String radioBgmId;
  final String? customBgmPath;
  final double radioBgmVolume;
  final DateTime updatedAt;
  const UserProfile({
    required this.id,
    required this.nickname,
    required this.userPronoun,
    required this.companionPronoun,
    required this.userGender,
    required this.userAge,
    required this.useCustomPronouns,
    required this.chronotype,
    required this.onboardingCompleted,
    required this.outputMode,
    required this.autoTextOnSilent,
    required this.activeThemeId,
    required this.activePersonaId,
    required this.activePetId,
    required this.petCustomizationsJson,
    required this.overlayEnabled,
    required this.overlaySize,
    required this.overlayOpacity,
    required this.overlayEdgeSide,
    required this.overlayYRatio,
    required this.quietModeEnabled,
    required this.signalAlarmEnabled,
    required this.signalTodoEnabled,
    required this.signalLateNightEnabled,
    required this.signalMoodEnabled,
    required this.radioBgmId,
    this.customBgmPath,
    required this.radioBgmVolume,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nickname'] = Variable<String>(nickname);
    map['user_pronoun'] = Variable<String>(userPronoun);
    map['companion_pronoun'] = Variable<String>(companionPronoun);
    map['user_gender'] = Variable<String>(userGender);
    map['user_age'] = Variable<int>(userAge);
    map['use_custom_pronouns'] = Variable<bool>(useCustomPronouns);
    map['chronotype'] = Variable<String>(chronotype);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['output_mode'] = Variable<String>(outputMode);
    map['auto_text_on_silent'] = Variable<bool>(autoTextOnSilent);
    map['active_theme_id'] = Variable<String>(activeThemeId);
    map['active_persona_id'] = Variable<String>(activePersonaId);
    map['active_pet_id'] = Variable<String>(activePetId);
    map['pet_customizations_json'] = Variable<String>(petCustomizationsJson);
    map['overlay_enabled'] = Variable<bool>(overlayEnabled);
    map['overlay_size'] = Variable<double>(overlaySize);
    map['overlay_opacity'] = Variable<double>(overlayOpacity);
    map['overlay_edge_side'] = Variable<String>(overlayEdgeSide);
    map['overlay_y_ratio'] = Variable<double>(overlayYRatio);
    map['quiet_mode_enabled'] = Variable<bool>(quietModeEnabled);
    map['signal_alarm_enabled'] = Variable<bool>(signalAlarmEnabled);
    map['signal_todo_enabled'] = Variable<bool>(signalTodoEnabled);
    map['signal_late_night_enabled'] = Variable<bool>(signalLateNightEnabled);
    map['signal_mood_enabled'] = Variable<bool>(signalMoodEnabled);
    map['radio_bgm_id'] = Variable<String>(radioBgmId);
    if (!nullToAbsent || customBgmPath != null) {
      map['custom_bgm_path'] = Variable<String>(customBgmPath);
    }
    map['radio_bgm_volume'] = Variable<double>(radioBgmVolume);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      nickname: Value(nickname),
      userPronoun: Value(userPronoun),
      companionPronoun: Value(companionPronoun),
      userGender: Value(userGender),
      userAge: Value(userAge),
      useCustomPronouns: Value(useCustomPronouns),
      chronotype: Value(chronotype),
      onboardingCompleted: Value(onboardingCompleted),
      outputMode: Value(outputMode),
      autoTextOnSilent: Value(autoTextOnSilent),
      activeThemeId: Value(activeThemeId),
      activePersonaId: Value(activePersonaId),
      activePetId: Value(activePetId),
      petCustomizationsJson: Value(petCustomizationsJson),
      overlayEnabled: Value(overlayEnabled),
      overlaySize: Value(overlaySize),
      overlayOpacity: Value(overlayOpacity),
      overlayEdgeSide: Value(overlayEdgeSide),
      overlayYRatio: Value(overlayYRatio),
      quietModeEnabled: Value(quietModeEnabled),
      signalAlarmEnabled: Value(signalAlarmEnabled),
      signalTodoEnabled: Value(signalTodoEnabled),
      signalLateNightEnabled: Value(signalLateNightEnabled),
      signalMoodEnabled: Value(signalMoodEnabled),
      radioBgmId: Value(radioBgmId),
      customBgmPath: customBgmPath == null && nullToAbsent
          ? const Value.absent()
          : Value(customBgmPath),
      radioBgmVolume: Value(radioBgmVolume),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfile(
      id: serializer.fromJson<int>(json['id']),
      nickname: serializer.fromJson<String>(json['nickname']),
      userPronoun: serializer.fromJson<String>(json['userPronoun']),
      companionPronoun: serializer.fromJson<String>(json['companionPronoun']),
      userGender: serializer.fromJson<String>(json['userGender']),
      userAge: serializer.fromJson<int>(json['userAge']),
      useCustomPronouns: serializer.fromJson<bool>(json['useCustomPronouns']),
      chronotype: serializer.fromJson<String>(json['chronotype']),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
      outputMode: serializer.fromJson<String>(json['outputMode']),
      autoTextOnSilent: serializer.fromJson<bool>(json['autoTextOnSilent']),
      activeThemeId: serializer.fromJson<String>(json['activeThemeId']),
      activePersonaId: serializer.fromJson<String>(json['activePersonaId']),
      activePetId: serializer.fromJson<String>(json['activePetId']),
      petCustomizationsJson: serializer.fromJson<String>(
        json['petCustomizationsJson'],
      ),
      overlayEnabled: serializer.fromJson<bool>(json['overlayEnabled']),
      overlaySize: serializer.fromJson<double>(json['overlaySize']),
      overlayOpacity: serializer.fromJson<double>(json['overlayOpacity']),
      overlayEdgeSide: serializer.fromJson<String>(json['overlayEdgeSide']),
      overlayYRatio: serializer.fromJson<double>(json['overlayYRatio']),
      quietModeEnabled: serializer.fromJson<bool>(json['quietModeEnabled']),
      signalAlarmEnabled: serializer.fromJson<bool>(json['signalAlarmEnabled']),
      signalTodoEnabled: serializer.fromJson<bool>(json['signalTodoEnabled']),
      signalLateNightEnabled: serializer.fromJson<bool>(
        json['signalLateNightEnabled'],
      ),
      signalMoodEnabled: serializer.fromJson<bool>(json['signalMoodEnabled']),
      radioBgmId: serializer.fromJson<String>(json['radioBgmId']),
      customBgmPath: serializer.fromJson<String?>(json['customBgmPath']),
      radioBgmVolume: serializer.fromJson<double>(json['radioBgmVolume']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nickname': serializer.toJson<String>(nickname),
      'userPronoun': serializer.toJson<String>(userPronoun),
      'companionPronoun': serializer.toJson<String>(companionPronoun),
      'userGender': serializer.toJson<String>(userGender),
      'userAge': serializer.toJson<int>(userAge),
      'useCustomPronouns': serializer.toJson<bool>(useCustomPronouns),
      'chronotype': serializer.toJson<String>(chronotype),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'outputMode': serializer.toJson<String>(outputMode),
      'autoTextOnSilent': serializer.toJson<bool>(autoTextOnSilent),
      'activeThemeId': serializer.toJson<String>(activeThemeId),
      'activePersonaId': serializer.toJson<String>(activePersonaId),
      'activePetId': serializer.toJson<String>(activePetId),
      'petCustomizationsJson': serializer.toJson<String>(petCustomizationsJson),
      'overlayEnabled': serializer.toJson<bool>(overlayEnabled),
      'overlaySize': serializer.toJson<double>(overlaySize),
      'overlayOpacity': serializer.toJson<double>(overlayOpacity),
      'overlayEdgeSide': serializer.toJson<String>(overlayEdgeSide),
      'overlayYRatio': serializer.toJson<double>(overlayYRatio),
      'quietModeEnabled': serializer.toJson<bool>(quietModeEnabled),
      'signalAlarmEnabled': serializer.toJson<bool>(signalAlarmEnabled),
      'signalTodoEnabled': serializer.toJson<bool>(signalTodoEnabled),
      'signalLateNightEnabled': serializer.toJson<bool>(signalLateNightEnabled),
      'signalMoodEnabled': serializer.toJson<bool>(signalMoodEnabled),
      'radioBgmId': serializer.toJson<String>(radioBgmId),
      'customBgmPath': serializer.toJson<String?>(customBgmPath),
      'radioBgmVolume': serializer.toJson<double>(radioBgmVolume),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserProfile copyWith({
    int? id,
    String? nickname,
    String? userPronoun,
    String? companionPronoun,
    String? userGender,
    int? userAge,
    bool? useCustomPronouns,
    String? chronotype,
    bool? onboardingCompleted,
    String? outputMode,
    bool? autoTextOnSilent,
    String? activeThemeId,
    String? activePersonaId,
    String? activePetId,
    String? petCustomizationsJson,
    bool? overlayEnabled,
    double? overlaySize,
    double? overlayOpacity,
    String? overlayEdgeSide,
    double? overlayYRatio,
    bool? quietModeEnabled,
    bool? signalAlarmEnabled,
    bool? signalTodoEnabled,
    bool? signalLateNightEnabled,
    bool? signalMoodEnabled,
    String? radioBgmId,
    Value<String?> customBgmPath = const Value.absent(),
    double? radioBgmVolume,
    DateTime? updatedAt,
  }) => UserProfile(
    id: id ?? this.id,
    nickname: nickname ?? this.nickname,
    userPronoun: userPronoun ?? this.userPronoun,
    companionPronoun: companionPronoun ?? this.companionPronoun,
    userGender: userGender ?? this.userGender,
    userAge: userAge ?? this.userAge,
    useCustomPronouns: useCustomPronouns ?? this.useCustomPronouns,
    chronotype: chronotype ?? this.chronotype,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    outputMode: outputMode ?? this.outputMode,
    autoTextOnSilent: autoTextOnSilent ?? this.autoTextOnSilent,
    activeThemeId: activeThemeId ?? this.activeThemeId,
    activePersonaId: activePersonaId ?? this.activePersonaId,
    activePetId: activePetId ?? this.activePetId,
    petCustomizationsJson: petCustomizationsJson ?? this.petCustomizationsJson,
    overlayEnabled: overlayEnabled ?? this.overlayEnabled,
    overlaySize: overlaySize ?? this.overlaySize,
    overlayOpacity: overlayOpacity ?? this.overlayOpacity,
    overlayEdgeSide: overlayEdgeSide ?? this.overlayEdgeSide,
    overlayYRatio: overlayYRatio ?? this.overlayYRatio,
    quietModeEnabled: quietModeEnabled ?? this.quietModeEnabled,
    signalAlarmEnabled: signalAlarmEnabled ?? this.signalAlarmEnabled,
    signalTodoEnabled: signalTodoEnabled ?? this.signalTodoEnabled,
    signalLateNightEnabled:
        signalLateNightEnabled ?? this.signalLateNightEnabled,
    signalMoodEnabled: signalMoodEnabled ?? this.signalMoodEnabled,
    radioBgmId: radioBgmId ?? this.radioBgmId,
    customBgmPath: customBgmPath.present
        ? customBgmPath.value
        : this.customBgmPath,
    radioBgmVolume: radioBgmVolume ?? this.radioBgmVolume,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserProfile copyWithCompanion(UserProfilesCompanion data) {
    return UserProfile(
      id: data.id.present ? data.id.value : this.id,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      userPronoun: data.userPronoun.present
          ? data.userPronoun.value
          : this.userPronoun,
      companionPronoun: data.companionPronoun.present
          ? data.companionPronoun.value
          : this.companionPronoun,
      userGender: data.userGender.present
          ? data.userGender.value
          : this.userGender,
      userAge: data.userAge.present ? data.userAge.value : this.userAge,
      useCustomPronouns: data.useCustomPronouns.present
          ? data.useCustomPronouns.value
          : this.useCustomPronouns,
      chronotype: data.chronotype.present
          ? data.chronotype.value
          : this.chronotype,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      outputMode: data.outputMode.present
          ? data.outputMode.value
          : this.outputMode,
      autoTextOnSilent: data.autoTextOnSilent.present
          ? data.autoTextOnSilent.value
          : this.autoTextOnSilent,
      activeThemeId: data.activeThemeId.present
          ? data.activeThemeId.value
          : this.activeThemeId,
      activePersonaId: data.activePersonaId.present
          ? data.activePersonaId.value
          : this.activePersonaId,
      activePetId: data.activePetId.present
          ? data.activePetId.value
          : this.activePetId,
      petCustomizationsJson: data.petCustomizationsJson.present
          ? data.petCustomizationsJson.value
          : this.petCustomizationsJson,
      overlayEnabled: data.overlayEnabled.present
          ? data.overlayEnabled.value
          : this.overlayEnabled,
      overlaySize: data.overlaySize.present
          ? data.overlaySize.value
          : this.overlaySize,
      overlayOpacity: data.overlayOpacity.present
          ? data.overlayOpacity.value
          : this.overlayOpacity,
      overlayEdgeSide: data.overlayEdgeSide.present
          ? data.overlayEdgeSide.value
          : this.overlayEdgeSide,
      overlayYRatio: data.overlayYRatio.present
          ? data.overlayYRatio.value
          : this.overlayYRatio,
      quietModeEnabled: data.quietModeEnabled.present
          ? data.quietModeEnabled.value
          : this.quietModeEnabled,
      signalAlarmEnabled: data.signalAlarmEnabled.present
          ? data.signalAlarmEnabled.value
          : this.signalAlarmEnabled,
      signalTodoEnabled: data.signalTodoEnabled.present
          ? data.signalTodoEnabled.value
          : this.signalTodoEnabled,
      signalLateNightEnabled: data.signalLateNightEnabled.present
          ? data.signalLateNightEnabled.value
          : this.signalLateNightEnabled,
      signalMoodEnabled: data.signalMoodEnabled.present
          ? data.signalMoodEnabled.value
          : this.signalMoodEnabled,
      radioBgmId: data.radioBgmId.present
          ? data.radioBgmId.value
          : this.radioBgmId,
      customBgmPath: data.customBgmPath.present
          ? data.customBgmPath.value
          : this.customBgmPath,
      radioBgmVolume: data.radioBgmVolume.present
          ? data.radioBgmVolume.value
          : this.radioBgmVolume,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfile(')
          ..write('id: $id, ')
          ..write('nickname: $nickname, ')
          ..write('userPronoun: $userPronoun, ')
          ..write('companionPronoun: $companionPronoun, ')
          ..write('userGender: $userGender, ')
          ..write('userAge: $userAge, ')
          ..write('useCustomPronouns: $useCustomPronouns, ')
          ..write('chronotype: $chronotype, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('outputMode: $outputMode, ')
          ..write('autoTextOnSilent: $autoTextOnSilent, ')
          ..write('activeThemeId: $activeThemeId, ')
          ..write('activePersonaId: $activePersonaId, ')
          ..write('activePetId: $activePetId, ')
          ..write('petCustomizationsJson: $petCustomizationsJson, ')
          ..write('overlayEnabled: $overlayEnabled, ')
          ..write('overlaySize: $overlaySize, ')
          ..write('overlayOpacity: $overlayOpacity, ')
          ..write('overlayEdgeSide: $overlayEdgeSide, ')
          ..write('overlayYRatio: $overlayYRatio, ')
          ..write('quietModeEnabled: $quietModeEnabled, ')
          ..write('signalAlarmEnabled: $signalAlarmEnabled, ')
          ..write('signalTodoEnabled: $signalTodoEnabled, ')
          ..write('signalLateNightEnabled: $signalLateNightEnabled, ')
          ..write('signalMoodEnabled: $signalMoodEnabled, ')
          ..write('radioBgmId: $radioBgmId, ')
          ..write('customBgmPath: $customBgmPath, ')
          ..write('radioBgmVolume: $radioBgmVolume, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    nickname,
    userPronoun,
    companionPronoun,
    userGender,
    userAge,
    useCustomPronouns,
    chronotype,
    onboardingCompleted,
    outputMode,
    autoTextOnSilent,
    activeThemeId,
    activePersonaId,
    activePetId,
    petCustomizationsJson,
    overlayEnabled,
    overlaySize,
    overlayOpacity,
    overlayEdgeSide,
    overlayYRatio,
    quietModeEnabled,
    signalAlarmEnabled,
    signalTodoEnabled,
    signalLateNightEnabled,
    signalMoodEnabled,
    radioBgmId,
    customBgmPath,
    radioBgmVolume,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfile &&
          other.id == this.id &&
          other.nickname == this.nickname &&
          other.userPronoun == this.userPronoun &&
          other.companionPronoun == this.companionPronoun &&
          other.userGender == this.userGender &&
          other.userAge == this.userAge &&
          other.useCustomPronouns == this.useCustomPronouns &&
          other.chronotype == this.chronotype &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.outputMode == this.outputMode &&
          other.autoTextOnSilent == this.autoTextOnSilent &&
          other.activeThemeId == this.activeThemeId &&
          other.activePersonaId == this.activePersonaId &&
          other.activePetId == this.activePetId &&
          other.petCustomizationsJson == this.petCustomizationsJson &&
          other.overlayEnabled == this.overlayEnabled &&
          other.overlaySize == this.overlaySize &&
          other.overlayOpacity == this.overlayOpacity &&
          other.overlayEdgeSide == this.overlayEdgeSide &&
          other.overlayYRatio == this.overlayYRatio &&
          other.quietModeEnabled == this.quietModeEnabled &&
          other.signalAlarmEnabled == this.signalAlarmEnabled &&
          other.signalTodoEnabled == this.signalTodoEnabled &&
          other.signalLateNightEnabled == this.signalLateNightEnabled &&
          other.signalMoodEnabled == this.signalMoodEnabled &&
          other.radioBgmId == this.radioBgmId &&
          other.customBgmPath == this.customBgmPath &&
          other.radioBgmVolume == this.radioBgmVolume &&
          other.updatedAt == this.updatedAt);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfile> {
  final Value<int> id;
  final Value<String> nickname;
  final Value<String> userPronoun;
  final Value<String> companionPronoun;
  final Value<String> userGender;
  final Value<int> userAge;
  final Value<bool> useCustomPronouns;
  final Value<String> chronotype;
  final Value<bool> onboardingCompleted;
  final Value<String> outputMode;
  final Value<bool> autoTextOnSilent;
  final Value<String> activeThemeId;
  final Value<String> activePersonaId;
  final Value<String> activePetId;
  final Value<String> petCustomizationsJson;
  final Value<bool> overlayEnabled;
  final Value<double> overlaySize;
  final Value<double> overlayOpacity;
  final Value<String> overlayEdgeSide;
  final Value<double> overlayYRatio;
  final Value<bool> quietModeEnabled;
  final Value<bool> signalAlarmEnabled;
  final Value<bool> signalTodoEnabled;
  final Value<bool> signalLateNightEnabled;
  final Value<bool> signalMoodEnabled;
  final Value<String> radioBgmId;
  final Value<String?> customBgmPath;
  final Value<double> radioBgmVolume;
  final Value<DateTime> updatedAt;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.nickname = const Value.absent(),
    this.userPronoun = const Value.absent(),
    this.companionPronoun = const Value.absent(),
    this.userGender = const Value.absent(),
    this.userAge = const Value.absent(),
    this.useCustomPronouns = const Value.absent(),
    this.chronotype = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.outputMode = const Value.absent(),
    this.autoTextOnSilent = const Value.absent(),
    this.activeThemeId = const Value.absent(),
    this.activePersonaId = const Value.absent(),
    this.activePetId = const Value.absent(),
    this.petCustomizationsJson = const Value.absent(),
    this.overlayEnabled = const Value.absent(),
    this.overlaySize = const Value.absent(),
    this.overlayOpacity = const Value.absent(),
    this.overlayEdgeSide = const Value.absent(),
    this.overlayYRatio = const Value.absent(),
    this.quietModeEnabled = const Value.absent(),
    this.signalAlarmEnabled = const Value.absent(),
    this.signalTodoEnabled = const Value.absent(),
    this.signalLateNightEnabled = const Value.absent(),
    this.signalMoodEnabled = const Value.absent(),
    this.radioBgmId = const Value.absent(),
    this.customBgmPath = const Value.absent(),
    this.radioBgmVolume = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.nickname = const Value.absent(),
    this.userPronoun = const Value.absent(),
    this.companionPronoun = const Value.absent(),
    this.userGender = const Value.absent(),
    this.userAge = const Value.absent(),
    this.useCustomPronouns = const Value.absent(),
    this.chronotype = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.outputMode = const Value.absent(),
    this.autoTextOnSilent = const Value.absent(),
    this.activeThemeId = const Value.absent(),
    this.activePersonaId = const Value.absent(),
    this.activePetId = const Value.absent(),
    this.petCustomizationsJson = const Value.absent(),
    this.overlayEnabled = const Value.absent(),
    this.overlaySize = const Value.absent(),
    this.overlayOpacity = const Value.absent(),
    this.overlayEdgeSide = const Value.absent(),
    this.overlayYRatio = const Value.absent(),
    this.quietModeEnabled = const Value.absent(),
    this.signalAlarmEnabled = const Value.absent(),
    this.signalTodoEnabled = const Value.absent(),
    this.signalLateNightEnabled = const Value.absent(),
    this.signalMoodEnabled = const Value.absent(),
    this.radioBgmId = const Value.absent(),
    this.customBgmPath = const Value.absent(),
    this.radioBgmVolume = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<UserProfile> custom({
    Expression<int>? id,
    Expression<String>? nickname,
    Expression<String>? userPronoun,
    Expression<String>? companionPronoun,
    Expression<String>? userGender,
    Expression<int>? userAge,
    Expression<bool>? useCustomPronouns,
    Expression<String>? chronotype,
    Expression<bool>? onboardingCompleted,
    Expression<String>? outputMode,
    Expression<bool>? autoTextOnSilent,
    Expression<String>? activeThemeId,
    Expression<String>? activePersonaId,
    Expression<String>? activePetId,
    Expression<String>? petCustomizationsJson,
    Expression<bool>? overlayEnabled,
    Expression<double>? overlaySize,
    Expression<double>? overlayOpacity,
    Expression<String>? overlayEdgeSide,
    Expression<double>? overlayYRatio,
    Expression<bool>? quietModeEnabled,
    Expression<bool>? signalAlarmEnabled,
    Expression<bool>? signalTodoEnabled,
    Expression<bool>? signalLateNightEnabled,
    Expression<bool>? signalMoodEnabled,
    Expression<String>? radioBgmId,
    Expression<String>? customBgmPath,
    Expression<double>? radioBgmVolume,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nickname != null) 'nickname': nickname,
      if (userPronoun != null) 'user_pronoun': userPronoun,
      if (companionPronoun != null) 'companion_pronoun': companionPronoun,
      if (userGender != null) 'user_gender': userGender,
      if (userAge != null) 'user_age': userAge,
      if (useCustomPronouns != null) 'use_custom_pronouns': useCustomPronouns,
      if (chronotype != null) 'chronotype': chronotype,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (outputMode != null) 'output_mode': outputMode,
      if (autoTextOnSilent != null) 'auto_text_on_silent': autoTextOnSilent,
      if (activeThemeId != null) 'active_theme_id': activeThemeId,
      if (activePersonaId != null) 'active_persona_id': activePersonaId,
      if (activePetId != null) 'active_pet_id': activePetId,
      if (petCustomizationsJson != null)
        'pet_customizations_json': petCustomizationsJson,
      if (overlayEnabled != null) 'overlay_enabled': overlayEnabled,
      if (overlaySize != null) 'overlay_size': overlaySize,
      if (overlayOpacity != null) 'overlay_opacity': overlayOpacity,
      if (overlayEdgeSide != null) 'overlay_edge_side': overlayEdgeSide,
      if (overlayYRatio != null) 'overlay_y_ratio': overlayYRatio,
      if (quietModeEnabled != null) 'quiet_mode_enabled': quietModeEnabled,
      if (signalAlarmEnabled != null)
        'signal_alarm_enabled': signalAlarmEnabled,
      if (signalTodoEnabled != null) 'signal_todo_enabled': signalTodoEnabled,
      if (signalLateNightEnabled != null)
        'signal_late_night_enabled': signalLateNightEnabled,
      if (signalMoodEnabled != null) 'signal_mood_enabled': signalMoodEnabled,
      if (radioBgmId != null) 'radio_bgm_id': radioBgmId,
      if (customBgmPath != null) 'custom_bgm_path': customBgmPath,
      if (radioBgmVolume != null) 'radio_bgm_volume': radioBgmVolume,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UserProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? nickname,
    Value<String>? userPronoun,
    Value<String>? companionPronoun,
    Value<String>? userGender,
    Value<int>? userAge,
    Value<bool>? useCustomPronouns,
    Value<String>? chronotype,
    Value<bool>? onboardingCompleted,
    Value<String>? outputMode,
    Value<bool>? autoTextOnSilent,
    Value<String>? activeThemeId,
    Value<String>? activePersonaId,
    Value<String>? activePetId,
    Value<String>? petCustomizationsJson,
    Value<bool>? overlayEnabled,
    Value<double>? overlaySize,
    Value<double>? overlayOpacity,
    Value<String>? overlayEdgeSide,
    Value<double>? overlayYRatio,
    Value<bool>? quietModeEnabled,
    Value<bool>? signalAlarmEnabled,
    Value<bool>? signalTodoEnabled,
    Value<bool>? signalLateNightEnabled,
    Value<bool>? signalMoodEnabled,
    Value<String>? radioBgmId,
    Value<String?>? customBgmPath,
    Value<double>? radioBgmVolume,
    Value<DateTime>? updatedAt,
  }) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      userPronoun: userPronoun ?? this.userPronoun,
      companionPronoun: companionPronoun ?? this.companionPronoun,
      userGender: userGender ?? this.userGender,
      userAge: userAge ?? this.userAge,
      useCustomPronouns: useCustomPronouns ?? this.useCustomPronouns,
      chronotype: chronotype ?? this.chronotype,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      outputMode: outputMode ?? this.outputMode,
      autoTextOnSilent: autoTextOnSilent ?? this.autoTextOnSilent,
      activeThemeId: activeThemeId ?? this.activeThemeId,
      activePersonaId: activePersonaId ?? this.activePersonaId,
      activePetId: activePetId ?? this.activePetId,
      petCustomizationsJson:
          petCustomizationsJson ?? this.petCustomizationsJson,
      overlayEnabled: overlayEnabled ?? this.overlayEnabled,
      overlaySize: overlaySize ?? this.overlaySize,
      overlayOpacity: overlayOpacity ?? this.overlayOpacity,
      overlayEdgeSide: overlayEdgeSide ?? this.overlayEdgeSide,
      overlayYRatio: overlayYRatio ?? this.overlayYRatio,
      quietModeEnabled: quietModeEnabled ?? this.quietModeEnabled,
      signalAlarmEnabled: signalAlarmEnabled ?? this.signalAlarmEnabled,
      signalTodoEnabled: signalTodoEnabled ?? this.signalTodoEnabled,
      signalLateNightEnabled:
          signalLateNightEnabled ?? this.signalLateNightEnabled,
      signalMoodEnabled: signalMoodEnabled ?? this.signalMoodEnabled,
      radioBgmId: radioBgmId ?? this.radioBgmId,
      customBgmPath: customBgmPath ?? this.customBgmPath,
      radioBgmVolume: radioBgmVolume ?? this.radioBgmVolume,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (userPronoun.present) {
      map['user_pronoun'] = Variable<String>(userPronoun.value);
    }
    if (companionPronoun.present) {
      map['companion_pronoun'] = Variable<String>(companionPronoun.value);
    }
    if (userGender.present) {
      map['user_gender'] = Variable<String>(userGender.value);
    }
    if (userAge.present) {
      map['user_age'] = Variable<int>(userAge.value);
    }
    if (useCustomPronouns.present) {
      map['use_custom_pronouns'] = Variable<bool>(useCustomPronouns.value);
    }
    if (chronotype.present) {
      map['chronotype'] = Variable<String>(chronotype.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (outputMode.present) {
      map['output_mode'] = Variable<String>(outputMode.value);
    }
    if (autoTextOnSilent.present) {
      map['auto_text_on_silent'] = Variable<bool>(autoTextOnSilent.value);
    }
    if (activeThemeId.present) {
      map['active_theme_id'] = Variable<String>(activeThemeId.value);
    }
    if (activePersonaId.present) {
      map['active_persona_id'] = Variable<String>(activePersonaId.value);
    }
    if (activePetId.present) {
      map['active_pet_id'] = Variable<String>(activePetId.value);
    }
    if (petCustomizationsJson.present) {
      map['pet_customizations_json'] = Variable<String>(
        petCustomizationsJson.value,
      );
    }
    if (overlayEnabled.present) {
      map['overlay_enabled'] = Variable<bool>(overlayEnabled.value);
    }
    if (overlaySize.present) {
      map['overlay_size'] = Variable<double>(overlaySize.value);
    }
    if (overlayOpacity.present) {
      map['overlay_opacity'] = Variable<double>(overlayOpacity.value);
    }
    if (overlayEdgeSide.present) {
      map['overlay_edge_side'] = Variable<String>(overlayEdgeSide.value);
    }
    if (overlayYRatio.present) {
      map['overlay_y_ratio'] = Variable<double>(overlayYRatio.value);
    }
    if (quietModeEnabled.present) {
      map['quiet_mode_enabled'] = Variable<bool>(quietModeEnabled.value);
    }
    if (signalAlarmEnabled.present) {
      map['signal_alarm_enabled'] = Variable<bool>(signalAlarmEnabled.value);
    }
    if (signalTodoEnabled.present) {
      map['signal_todo_enabled'] = Variable<bool>(signalTodoEnabled.value);
    }
    if (signalLateNightEnabled.present) {
      map['signal_late_night_enabled'] = Variable<bool>(
        signalLateNightEnabled.value,
      );
    }
    if (signalMoodEnabled.present) {
      map['signal_mood_enabled'] = Variable<bool>(signalMoodEnabled.value);
    }
    if (radioBgmId.present) {
      map['radio_bgm_id'] = Variable<String>(radioBgmId.value);
    }
    if (customBgmPath.present) {
      map['custom_bgm_path'] = Variable<String>(customBgmPath.value);
    }
    if (radioBgmVolume.present) {
      map['radio_bgm_volume'] = Variable<double>(radioBgmVolume.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('nickname: $nickname, ')
          ..write('userPronoun: $userPronoun, ')
          ..write('companionPronoun: $companionPronoun, ')
          ..write('userGender: $userGender, ')
          ..write('userAge: $userAge, ')
          ..write('useCustomPronouns: $useCustomPronouns, ')
          ..write('chronotype: $chronotype, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('outputMode: $outputMode, ')
          ..write('autoTextOnSilent: $autoTextOnSilent, ')
          ..write('activeThemeId: $activeThemeId, ')
          ..write('activePersonaId: $activePersonaId, ')
          ..write('activePetId: $activePetId, ')
          ..write('petCustomizationsJson: $petCustomizationsJson, ')
          ..write('overlayEnabled: $overlayEnabled, ')
          ..write('overlaySize: $overlaySize, ')
          ..write('overlayOpacity: $overlayOpacity, ')
          ..write('overlayEdgeSide: $overlayEdgeSide, ')
          ..write('overlayYRatio: $overlayYRatio, ')
          ..write('quietModeEnabled: $quietModeEnabled, ')
          ..write('signalAlarmEnabled: $signalAlarmEnabled, ')
          ..write('signalTodoEnabled: $signalTodoEnabled, ')
          ..write('signalLateNightEnabled: $signalLateNightEnabled, ')
          ..write('signalMoodEnabled: $signalMoodEnabled, ')
          ..write('radioBgmId: $radioBgmId, ')
          ..write('customBgmPath: $customBgmPath, ')
          ..write('radioBgmVolume: $radioBgmVolume, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DailyRoutineBlocksTable extends DailyRoutineBlocks
    with TableInfo<$DailyRoutineBlocksTable, DailyRoutineBlock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyRoutineBlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dayTypeMeta = const VerificationMeta(
    'dayType',
  );
  @override
  late final GeneratedColumn<String> dayType = GeneratedColumn<String>(
    'day_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blockTypeMeta = const VerificationMeta(
    'blockType',
  );
  @override
  late final GeneratedColumn<String> blockType = GeneratedColumn<String>(
    'block_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMinuteMeta = const VerificationMeta(
    'startMinute',
  );
  @override
  late final GeneratedColumn<int> startMinute = GeneratedColumn<int>(
    'start_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMinuteMeta = const VerificationMeta(
    'endMinute',
  );
  @override
  late final GeneratedColumn<int> endMinute = GeneratedColumn<int>(
    'end_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _strictDndMeta = const VerificationMeta(
    'strictDnd',
  );
  @override
  late final GeneratedColumn<bool> strictDnd = GeneratedColumn<bool>(
    'strict_dnd',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("strict_dnd" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dayType,
    blockType,
    label,
    startMinute,
    endMinute,
    strictDnd,
    isEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_routine_blocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyRoutineBlock> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day_type')) {
      context.handle(
        _dayTypeMeta,
        dayType.isAcceptableOrUnknown(data['day_type']!, _dayTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_dayTypeMeta);
    }
    if (data.containsKey('block_type')) {
      context.handle(
        _blockTypeMeta,
        blockType.isAcceptableOrUnknown(data['block_type']!, _blockTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_blockTypeMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('start_minute')) {
      context.handle(
        _startMinuteMeta,
        startMinute.isAcceptableOrUnknown(
          data['start_minute']!,
          _startMinuteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startMinuteMeta);
    }
    if (data.containsKey('end_minute')) {
      context.handle(
        _endMinuteMeta,
        endMinute.isAcceptableOrUnknown(data['end_minute']!, _endMinuteMeta),
      );
    } else if (isInserting) {
      context.missing(_endMinuteMeta);
    }
    if (data.containsKey('strict_dnd')) {
      context.handle(
        _strictDndMeta,
        strictDnd.isAcceptableOrUnknown(data['strict_dnd']!, _strictDndMeta),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyRoutineBlock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyRoutineBlock(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dayType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_type'],
      )!,
      blockType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}block_type'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      )!,
      endMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_minute'],
      )!,
      strictDnd: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}strict_dnd'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
    );
  }

  @override
  $DailyRoutineBlocksTable createAlias(String alias) {
    return $DailyRoutineBlocksTable(attachedDatabase, alias);
  }
}

class DailyRoutineBlock extends DataClass
    implements Insertable<DailyRoutineBlock> {
  final int id;
  final String dayType;
  final String blockType;
  final String label;
  final int startMinute;
  final int endMinute;
  final bool strictDnd;
  final bool isEnabled;
  const DailyRoutineBlock({
    required this.id,
    required this.dayType,
    required this.blockType,
    required this.label,
    required this.startMinute,
    required this.endMinute,
    required this.strictDnd,
    required this.isEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['day_type'] = Variable<String>(dayType);
    map['block_type'] = Variable<String>(blockType);
    map['label'] = Variable<String>(label);
    map['start_minute'] = Variable<int>(startMinute);
    map['end_minute'] = Variable<int>(endMinute);
    map['strict_dnd'] = Variable<bool>(strictDnd);
    map['is_enabled'] = Variable<bool>(isEnabled);
    return map;
  }

  DailyRoutineBlocksCompanion toCompanion(bool nullToAbsent) {
    return DailyRoutineBlocksCompanion(
      id: Value(id),
      dayType: Value(dayType),
      blockType: Value(blockType),
      label: Value(label),
      startMinute: Value(startMinute),
      endMinute: Value(endMinute),
      strictDnd: Value(strictDnd),
      isEnabled: Value(isEnabled),
    );
  }

  factory DailyRoutineBlock.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyRoutineBlock(
      id: serializer.fromJson<int>(json['id']),
      dayType: serializer.fromJson<String>(json['dayType']),
      blockType: serializer.fromJson<String>(json['blockType']),
      label: serializer.fromJson<String>(json['label']),
      startMinute: serializer.fromJson<int>(json['startMinute']),
      endMinute: serializer.fromJson<int>(json['endMinute']),
      strictDnd: serializer.fromJson<bool>(json['strictDnd']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dayType': serializer.toJson<String>(dayType),
      'blockType': serializer.toJson<String>(blockType),
      'label': serializer.toJson<String>(label),
      'startMinute': serializer.toJson<int>(startMinute),
      'endMinute': serializer.toJson<int>(endMinute),
      'strictDnd': serializer.toJson<bool>(strictDnd),
      'isEnabled': serializer.toJson<bool>(isEnabled),
    };
  }

  DailyRoutineBlock copyWith({
    int? id,
    String? dayType,
    String? blockType,
    String? label,
    int? startMinute,
    int? endMinute,
    bool? strictDnd,
    bool? isEnabled,
  }) => DailyRoutineBlock(
    id: id ?? this.id,
    dayType: dayType ?? this.dayType,
    blockType: blockType ?? this.blockType,
    label: label ?? this.label,
    startMinute: startMinute ?? this.startMinute,
    endMinute: endMinute ?? this.endMinute,
    strictDnd: strictDnd ?? this.strictDnd,
    isEnabled: isEnabled ?? this.isEnabled,
  );
  DailyRoutineBlock copyWithCompanion(DailyRoutineBlocksCompanion data) {
    return DailyRoutineBlock(
      id: data.id.present ? data.id.value : this.id,
      dayType: data.dayType.present ? data.dayType.value : this.dayType,
      blockType: data.blockType.present ? data.blockType.value : this.blockType,
      label: data.label.present ? data.label.value : this.label,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      endMinute: data.endMinute.present ? data.endMinute.value : this.endMinute,
      strictDnd: data.strictDnd.present ? data.strictDnd.value : this.strictDnd,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyRoutineBlock(')
          ..write('id: $id, ')
          ..write('dayType: $dayType, ')
          ..write('blockType: $blockType, ')
          ..write('label: $label, ')
          ..write('startMinute: $startMinute, ')
          ..write('endMinute: $endMinute, ')
          ..write('strictDnd: $strictDnd, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dayType,
    blockType,
    label,
    startMinute,
    endMinute,
    strictDnd,
    isEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyRoutineBlock &&
          other.id == this.id &&
          other.dayType == this.dayType &&
          other.blockType == this.blockType &&
          other.label == this.label &&
          other.startMinute == this.startMinute &&
          other.endMinute == this.endMinute &&
          other.strictDnd == this.strictDnd &&
          other.isEnabled == this.isEnabled);
}

class DailyRoutineBlocksCompanion extends UpdateCompanion<DailyRoutineBlock> {
  final Value<int> id;
  final Value<String> dayType;
  final Value<String> blockType;
  final Value<String> label;
  final Value<int> startMinute;
  final Value<int> endMinute;
  final Value<bool> strictDnd;
  final Value<bool> isEnabled;
  const DailyRoutineBlocksCompanion({
    this.id = const Value.absent(),
    this.dayType = const Value.absent(),
    this.blockType = const Value.absent(),
    this.label = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.endMinute = const Value.absent(),
    this.strictDnd = const Value.absent(),
    this.isEnabled = const Value.absent(),
  });
  DailyRoutineBlocksCompanion.insert({
    this.id = const Value.absent(),
    required String dayType,
    required String blockType,
    required String label,
    required int startMinute,
    required int endMinute,
    this.strictDnd = const Value.absent(),
    this.isEnabled = const Value.absent(),
  }) : dayType = Value(dayType),
       blockType = Value(blockType),
       label = Value(label),
       startMinute = Value(startMinute),
       endMinute = Value(endMinute);
  static Insertable<DailyRoutineBlock> custom({
    Expression<int>? id,
    Expression<String>? dayType,
    Expression<String>? blockType,
    Expression<String>? label,
    Expression<int>? startMinute,
    Expression<int>? endMinute,
    Expression<bool>? strictDnd,
    Expression<bool>? isEnabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dayType != null) 'day_type': dayType,
      if (blockType != null) 'block_type': blockType,
      if (label != null) 'label': label,
      if (startMinute != null) 'start_minute': startMinute,
      if (endMinute != null) 'end_minute': endMinute,
      if (strictDnd != null) 'strict_dnd': strictDnd,
      if (isEnabled != null) 'is_enabled': isEnabled,
    });
  }

  DailyRoutineBlocksCompanion copyWith({
    Value<int>? id,
    Value<String>? dayType,
    Value<String>? blockType,
    Value<String>? label,
    Value<int>? startMinute,
    Value<int>? endMinute,
    Value<bool>? strictDnd,
    Value<bool>? isEnabled,
  }) {
    return DailyRoutineBlocksCompanion(
      id: id ?? this.id,
      dayType: dayType ?? this.dayType,
      blockType: blockType ?? this.blockType,
      label: label ?? this.label,
      startMinute: startMinute ?? this.startMinute,
      endMinute: endMinute ?? this.endMinute,
      strictDnd: strictDnd ?? this.strictDnd,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dayType.present) {
      map['day_type'] = Variable<String>(dayType.value);
    }
    if (blockType.present) {
      map['block_type'] = Variable<String>(blockType.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (endMinute.present) {
      map['end_minute'] = Variable<int>(endMinute.value);
    }
    if (strictDnd.present) {
      map['strict_dnd'] = Variable<bool>(strictDnd.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyRoutineBlocksCompanion(')
          ..write('id: $id, ')
          ..write('dayType: $dayType, ')
          ..write('blockType: $blockType, ')
          ..write('label: $label, ')
          ..write('startMinute: $startMinute, ')
          ..write('endMinute: $endMinute, ')
          ..write('strictDnd: $strictDnd, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }
}

class $AlarmsTable extends Alarms with TableInfo<$AlarmsTable, Alarm> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlarmsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Báo thức'),
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repeatDaysJsonMeta = const VerificationMeta(
    'repeatDaysJson',
  );
  @override
  late final GeneratedColumn<String> repeatDaysJson = GeneratedColumn<String>(
    'repeat_days_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ringtoneAssetMeta = const VerificationMeta(
    'ringtoneAsset',
  );
  @override
  late final GeneratedColumn<String> ringtoneAsset = GeneratedColumn<String>(
    'ringtone_asset',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('assets/audio/rings/morning_chime.wav'),
  );
  static const VerificationMeta _personaIdMeta = const VerificationMeta(
    'personaId',
  );
  @override
  late final GeneratedColumn<String> personaId = GeneratedColumn<String>(
    'persona_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readTodosAfterMeta = const VerificationMeta(
    'readTodosAfter',
  );
  @override
  late final GeneratedColumn<bool> readTodosAfter = GeneratedColumn<bool>(
    'read_todos_after',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("read_todos_after" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _snoozeMinutesMeta = const VerificationMeta(
    'snoozeMinutes',
  );
  @override
  late final GeneratedColumn<int> snoozeMinutes = GeneratedColumn<int>(
    'snooze_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _volumeMeta = const VerificationMeta('volume');
  @override
  late final GeneratedColumn<double> volume = GeneratedColumn<double>(
    'volume',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.85),
  );
  static const VerificationMeta _fadeInSecondsMeta = const VerificationMeta(
    'fadeInSeconds',
  );
  @override
  late final GeneratedColumn<int> fadeInSeconds = GeneratedColumn<int>(
    'fade_in_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    label,
    hour,
    minute,
    repeatDaysJson,
    isEnabled,
    ringtoneAsset,
    personaId,
    readTodosAfter,
    snoozeMinutes,
    volume,
    fadeInSeconds,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alarms';
  @override
  VerificationContext validateIntegrity(
    Insertable<Alarm> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    } else if (isInserting) {
      context.missing(_hourMeta);
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    } else if (isInserting) {
      context.missing(_minuteMeta);
    }
    if (data.containsKey('repeat_days_json')) {
      context.handle(
        _repeatDaysJsonMeta,
        repeatDaysJson.isAcceptableOrUnknown(
          data['repeat_days_json']!,
          _repeatDaysJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('ringtone_asset')) {
      context.handle(
        _ringtoneAssetMeta,
        ringtoneAsset.isAcceptableOrUnknown(
          data['ringtone_asset']!,
          _ringtoneAssetMeta,
        ),
      );
    }
    if (data.containsKey('persona_id')) {
      context.handle(
        _personaIdMeta,
        personaId.isAcceptableOrUnknown(data['persona_id']!, _personaIdMeta),
      );
    }
    if (data.containsKey('read_todos_after')) {
      context.handle(
        _readTodosAfterMeta,
        readTodosAfter.isAcceptableOrUnknown(
          data['read_todos_after']!,
          _readTodosAfterMeta,
        ),
      );
    }
    if (data.containsKey('snooze_minutes')) {
      context.handle(
        _snoozeMinutesMeta,
        snoozeMinutes.isAcceptableOrUnknown(
          data['snooze_minutes']!,
          _snoozeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('volume')) {
      context.handle(
        _volumeMeta,
        volume.isAcceptableOrUnknown(data['volume']!, _volumeMeta),
      );
    }
    if (data.containsKey('fade_in_seconds')) {
      context.handle(
        _fadeInSecondsMeta,
        fadeInSeconds.isAcceptableOrUnknown(
          data['fade_in_seconds']!,
          _fadeInSecondsMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Alarm map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Alarm(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
      repeatDaysJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_days_json'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      ringtoneAsset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ringtone_asset'],
      )!,
      personaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}persona_id'],
      ),
      readTodosAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}read_todos_after'],
      )!,
      snoozeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snooze_minutes'],
      )!,
      volume: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volume'],
      )!,
      fadeInSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fade_in_seconds'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AlarmsTable createAlias(String alias) {
    return $AlarmsTable(attachedDatabase, alias);
  }
}

class Alarm extends DataClass implements Insertable<Alarm> {
  final int id;
  final String label;
  final int hour;
  final int minute;
  final String repeatDaysJson;
  final bool isEnabled;
  final String ringtoneAsset;
  final String? personaId;
  final bool readTodosAfter;
  final int snoozeMinutes;
  final double volume;
  final int fadeInSeconds;
  final DateTime createdAt;
  const Alarm({
    required this.id,
    required this.label,
    required this.hour,
    required this.minute,
    required this.repeatDaysJson,
    required this.isEnabled,
    required this.ringtoneAsset,
    this.personaId,
    required this.readTodosAfter,
    required this.snoozeMinutes,
    required this.volume,
    required this.fadeInSeconds,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['label'] = Variable<String>(label);
    map['hour'] = Variable<int>(hour);
    map['minute'] = Variable<int>(minute);
    map['repeat_days_json'] = Variable<String>(repeatDaysJson);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['ringtone_asset'] = Variable<String>(ringtoneAsset);
    if (!nullToAbsent || personaId != null) {
      map['persona_id'] = Variable<String>(personaId);
    }
    map['read_todos_after'] = Variable<bool>(readTodosAfter);
    map['snooze_minutes'] = Variable<int>(snoozeMinutes);
    map['volume'] = Variable<double>(volume);
    map['fade_in_seconds'] = Variable<int>(fadeInSeconds);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AlarmsCompanion toCompanion(bool nullToAbsent) {
    return AlarmsCompanion(
      id: Value(id),
      label: Value(label),
      hour: Value(hour),
      minute: Value(minute),
      repeatDaysJson: Value(repeatDaysJson),
      isEnabled: Value(isEnabled),
      ringtoneAsset: Value(ringtoneAsset),
      personaId: personaId == null && nullToAbsent
          ? const Value.absent()
          : Value(personaId),
      readTodosAfter: Value(readTodosAfter),
      snoozeMinutes: Value(snoozeMinutes),
      volume: Value(volume),
      fadeInSeconds: Value(fadeInSeconds),
      createdAt: Value(createdAt),
    );
  }

  factory Alarm.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Alarm(
      id: serializer.fromJson<int>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      hour: serializer.fromJson<int>(json['hour']),
      minute: serializer.fromJson<int>(json['minute']),
      repeatDaysJson: serializer.fromJson<String>(json['repeatDaysJson']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      ringtoneAsset: serializer.fromJson<String>(json['ringtoneAsset']),
      personaId: serializer.fromJson<String?>(json['personaId']),
      readTodosAfter: serializer.fromJson<bool>(json['readTodosAfter']),
      snoozeMinutes: serializer.fromJson<int>(json['snoozeMinutes']),
      volume: serializer.fromJson<double>(json['volume']),
      fadeInSeconds: serializer.fromJson<int>(json['fadeInSeconds']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'label': serializer.toJson<String>(label),
      'hour': serializer.toJson<int>(hour),
      'minute': serializer.toJson<int>(minute),
      'repeatDaysJson': serializer.toJson<String>(repeatDaysJson),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'ringtoneAsset': serializer.toJson<String>(ringtoneAsset),
      'personaId': serializer.toJson<String?>(personaId),
      'readTodosAfter': serializer.toJson<bool>(readTodosAfter),
      'snoozeMinutes': serializer.toJson<int>(snoozeMinutes),
      'volume': serializer.toJson<double>(volume),
      'fadeInSeconds': serializer.toJson<int>(fadeInSeconds),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Alarm copyWith({
    int? id,
    String? label,
    int? hour,
    int? minute,
    String? repeatDaysJson,
    bool? isEnabled,
    String? ringtoneAsset,
    Value<String?> personaId = const Value.absent(),
    bool? readTodosAfter,
    int? snoozeMinutes,
    double? volume,
    int? fadeInSeconds,
    DateTime? createdAt,
  }) => Alarm(
    id: id ?? this.id,
    label: label ?? this.label,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    repeatDaysJson: repeatDaysJson ?? this.repeatDaysJson,
    isEnabled: isEnabled ?? this.isEnabled,
    ringtoneAsset: ringtoneAsset ?? this.ringtoneAsset,
    personaId: personaId.present ? personaId.value : this.personaId,
    readTodosAfter: readTodosAfter ?? this.readTodosAfter,
    snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
    volume: volume ?? this.volume,
    fadeInSeconds: fadeInSeconds ?? this.fadeInSeconds,
    createdAt: createdAt ?? this.createdAt,
  );
  Alarm copyWithCompanion(AlarmsCompanion data) {
    return Alarm(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      hour: data.hour.present ? data.hour.value : this.hour,
      minute: data.minute.present ? data.minute.value : this.minute,
      repeatDaysJson: data.repeatDaysJson.present
          ? data.repeatDaysJson.value
          : this.repeatDaysJson,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      ringtoneAsset: data.ringtoneAsset.present
          ? data.ringtoneAsset.value
          : this.ringtoneAsset,
      personaId: data.personaId.present ? data.personaId.value : this.personaId,
      readTodosAfter: data.readTodosAfter.present
          ? data.readTodosAfter.value
          : this.readTodosAfter,
      snoozeMinutes: data.snoozeMinutes.present
          ? data.snoozeMinutes.value
          : this.snoozeMinutes,
      volume: data.volume.present ? data.volume.value : this.volume,
      fadeInSeconds: data.fadeInSeconds.present
          ? data.fadeInSeconds.value
          : this.fadeInSeconds,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Alarm(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('repeatDaysJson: $repeatDaysJson, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('ringtoneAsset: $ringtoneAsset, ')
          ..write('personaId: $personaId, ')
          ..write('readTodosAfter: $readTodosAfter, ')
          ..write('snoozeMinutes: $snoozeMinutes, ')
          ..write('volume: $volume, ')
          ..write('fadeInSeconds: $fadeInSeconds, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    label,
    hour,
    minute,
    repeatDaysJson,
    isEnabled,
    ringtoneAsset,
    personaId,
    readTodosAfter,
    snoozeMinutes,
    volume,
    fadeInSeconds,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Alarm &&
          other.id == this.id &&
          other.label == this.label &&
          other.hour == this.hour &&
          other.minute == this.minute &&
          other.repeatDaysJson == this.repeatDaysJson &&
          other.isEnabled == this.isEnabled &&
          other.ringtoneAsset == this.ringtoneAsset &&
          other.personaId == this.personaId &&
          other.readTodosAfter == this.readTodosAfter &&
          other.snoozeMinutes == this.snoozeMinutes &&
          other.volume == this.volume &&
          other.fadeInSeconds == this.fadeInSeconds &&
          other.createdAt == this.createdAt);
}

class AlarmsCompanion extends UpdateCompanion<Alarm> {
  final Value<int> id;
  final Value<String> label;
  final Value<int> hour;
  final Value<int> minute;
  final Value<String> repeatDaysJson;
  final Value<bool> isEnabled;
  final Value<String> ringtoneAsset;
  final Value<String?> personaId;
  final Value<bool> readTodosAfter;
  final Value<int> snoozeMinutes;
  final Value<double> volume;
  final Value<int> fadeInSeconds;
  final Value<DateTime> createdAt;
  const AlarmsCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.repeatDaysJson = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.ringtoneAsset = const Value.absent(),
    this.personaId = const Value.absent(),
    this.readTodosAfter = const Value.absent(),
    this.snoozeMinutes = const Value.absent(),
    this.volume = const Value.absent(),
    this.fadeInSeconds = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AlarmsCompanion.insert({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    required int hour,
    required int minute,
    this.repeatDaysJson = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.ringtoneAsset = const Value.absent(),
    this.personaId = const Value.absent(),
    this.readTodosAfter = const Value.absent(),
    this.snoozeMinutes = const Value.absent(),
    this.volume = const Value.absent(),
    this.fadeInSeconds = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : hour = Value(hour),
       minute = Value(minute);
  static Insertable<Alarm> custom({
    Expression<int>? id,
    Expression<String>? label,
    Expression<int>? hour,
    Expression<int>? minute,
    Expression<String>? repeatDaysJson,
    Expression<bool>? isEnabled,
    Expression<String>? ringtoneAsset,
    Expression<String>? personaId,
    Expression<bool>? readTodosAfter,
    Expression<int>? snoozeMinutes,
    Expression<double>? volume,
    Expression<int>? fadeInSeconds,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (hour != null) 'hour': hour,
      if (minute != null) 'minute': minute,
      if (repeatDaysJson != null) 'repeat_days_json': repeatDaysJson,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (ringtoneAsset != null) 'ringtone_asset': ringtoneAsset,
      if (personaId != null) 'persona_id': personaId,
      if (readTodosAfter != null) 'read_todos_after': readTodosAfter,
      if (snoozeMinutes != null) 'snooze_minutes': snoozeMinutes,
      if (volume != null) 'volume': volume,
      if (fadeInSeconds != null) 'fade_in_seconds': fadeInSeconds,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AlarmsCompanion copyWith({
    Value<int>? id,
    Value<String>? label,
    Value<int>? hour,
    Value<int>? minute,
    Value<String>? repeatDaysJson,
    Value<bool>? isEnabled,
    Value<String>? ringtoneAsset,
    Value<String?>? personaId,
    Value<bool>? readTodosAfter,
    Value<int>? snoozeMinutes,
    Value<double>? volume,
    Value<int>? fadeInSeconds,
    Value<DateTime>? createdAt,
  }) {
    return AlarmsCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      repeatDaysJson: repeatDaysJson ?? this.repeatDaysJson,
      isEnabled: isEnabled ?? this.isEnabled,
      ringtoneAsset: ringtoneAsset ?? this.ringtoneAsset,
      personaId: personaId ?? this.personaId,
      readTodosAfter: readTodosAfter ?? this.readTodosAfter,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      volume: volume ?? this.volume,
      fadeInSeconds: fadeInSeconds ?? this.fadeInSeconds,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (repeatDaysJson.present) {
      map['repeat_days_json'] = Variable<String>(repeatDaysJson.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (ringtoneAsset.present) {
      map['ringtone_asset'] = Variable<String>(ringtoneAsset.value);
    }
    if (personaId.present) {
      map['persona_id'] = Variable<String>(personaId.value);
    }
    if (readTodosAfter.present) {
      map['read_todos_after'] = Variable<bool>(readTodosAfter.value);
    }
    if (snoozeMinutes.present) {
      map['snooze_minutes'] = Variable<int>(snoozeMinutes.value);
    }
    if (volume.present) {
      map['volume'] = Variable<double>(volume.value);
    }
    if (fadeInSeconds.present) {
      map['fade_in_seconds'] = Variable<int>(fadeInSeconds.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlarmsCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('repeatDaysJson: $repeatDaysJson, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('ringtoneAsset: $ringtoneAsset, ')
          ..write('personaId: $personaId, ')
          ..write('readTodosAfter: $readTodosAfter, ')
          ..write('snoozeMinutes: $snoozeMinutes, ')
          ..write('volume: $volume, ')
          ..write('fadeInSeconds: $fadeInSeconds, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TodosTable extends Todos with TableInfo<$TodosTable, Todo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TodosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderTimeMeta = const VerificationMeta(
    'reminderTime',
  );
  @override
  late final GeneratedColumn<DateTime> reminderTime = GeneratedColumn<DateTime>(
    'reminder_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _effortTagMeta = const VerificationMeta(
    'effortTag',
  );
  @override
  late final GeneratedColumn<String> effortTag = GeneratedColumn<String>(
    'effort_tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normal'),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _rescheduleCountMeta = const VerificationMeta(
    'rescheduleCount',
  );
  @override
  late final GeneratedColumn<int> rescheduleCount = GeneratedColumn<int>(
    'reschedule_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    note,
    dueDate,
    reminderTime,
    priority,
    effortTag,
    isCompleted,
    rescheduleCount,
    completedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'todos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Todo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
        _reminderTimeMeta,
        reminderTime.isAcceptableOrUnknown(
          data['reminder_time']!,
          _reminderTimeMeta,
        ),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('effort_tag')) {
      context.handle(
        _effortTagMeta,
        effortTag.isAcceptableOrUnknown(data['effort_tag']!, _effortTagMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('reschedule_count')) {
      context.handle(
        _rescheduleCountMeta,
        rescheduleCount.isAcceptableOrUnknown(
          data['reschedule_count']!,
          _rescheduleCountMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Todo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Todo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      reminderTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reminder_time'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      effortTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effort_tag'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      rescheduleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reschedule_count'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TodosTable createAlias(String alias) {
    return $TodosTable(attachedDatabase, alias);
  }
}

class Todo extends DataClass implements Insertable<Todo> {
  final int id;
  final String title;
  final String? note;
  final DateTime? dueDate;
  final DateTime? reminderTime;
  final int priority;
  final String effortTag;
  final bool isCompleted;
  final int rescheduleCount;
  final DateTime? completedAt;
  final DateTime createdAt;
  const Todo({
    required this.id,
    required this.title,
    this.note,
    this.dueDate,
    this.reminderTime,
    required this.priority,
    required this.effortTag,
    required this.isCompleted,
    required this.rescheduleCount,
    this.completedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    if (!nullToAbsent || reminderTime != null) {
      map['reminder_time'] = Variable<DateTime>(reminderTime);
    }
    map['priority'] = Variable<int>(priority);
    map['effort_tag'] = Variable<String>(effortTag);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['reschedule_count'] = Variable<int>(rescheduleCount);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TodosCompanion toCompanion(bool nullToAbsent) {
    return TodosCompanion(
      id: Value(id),
      title: Value(title),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      reminderTime: reminderTime == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderTime),
      priority: Value(priority),
      effortTag: Value(effortTag),
      isCompleted: Value(isCompleted),
      rescheduleCount: Value(rescheduleCount),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      createdAt: Value(createdAt),
    );
  }

  factory Todo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Todo(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      note: serializer.fromJson<String?>(json['note']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      reminderTime: serializer.fromJson<DateTime?>(json['reminderTime']),
      priority: serializer.fromJson<int>(json['priority']),
      effortTag: serializer.fromJson<String>(json['effortTag']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      rescheduleCount: serializer.fromJson<int>(json['rescheduleCount']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'note': serializer.toJson<String?>(note),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'reminderTime': serializer.toJson<DateTime?>(reminderTime),
      'priority': serializer.toJson<int>(priority),
      'effortTag': serializer.toJson<String>(effortTag),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'rescheduleCount': serializer.toJson<int>(rescheduleCount),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Todo copyWith({
    int? id,
    String? title,
    Value<String?> note = const Value.absent(),
    Value<DateTime?> dueDate = const Value.absent(),
    Value<DateTime?> reminderTime = const Value.absent(),
    int? priority,
    String? effortTag,
    bool? isCompleted,
    int? rescheduleCount,
    Value<DateTime?> completedAt = const Value.absent(),
    DateTime? createdAt,
  }) => Todo(
    id: id ?? this.id,
    title: title ?? this.title,
    note: note.present ? note.value : this.note,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    reminderTime: reminderTime.present ? reminderTime.value : this.reminderTime,
    priority: priority ?? this.priority,
    effortTag: effortTag ?? this.effortTag,
    isCompleted: isCompleted ?? this.isCompleted,
    rescheduleCount: rescheduleCount ?? this.rescheduleCount,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  Todo copyWithCompanion(TodosCompanion data) {
    return Todo(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      note: data.note.present ? data.note.value : this.note,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      priority: data.priority.present ? data.priority.value : this.priority,
      effortTag: data.effortTag.present ? data.effortTag.value : this.effortTag,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      rescheduleCount: data.rescheduleCount.present
          ? data.rescheduleCount.value
          : this.rescheduleCount,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Todo(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('dueDate: $dueDate, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('priority: $priority, ')
          ..write('effortTag: $effortTag, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('rescheduleCount: $rescheduleCount, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    note,
    dueDate,
    reminderTime,
    priority,
    effortTag,
    isCompleted,
    rescheduleCount,
    completedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Todo &&
          other.id == this.id &&
          other.title == this.title &&
          other.note == this.note &&
          other.dueDate == this.dueDate &&
          other.reminderTime == this.reminderTime &&
          other.priority == this.priority &&
          other.effortTag == this.effortTag &&
          other.isCompleted == this.isCompleted &&
          other.rescheduleCount == this.rescheduleCount &&
          other.completedAt == this.completedAt &&
          other.createdAt == this.createdAt);
}

class TodosCompanion extends UpdateCompanion<Todo> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> note;
  final Value<DateTime?> dueDate;
  final Value<DateTime?> reminderTime;
  final Value<int> priority;
  final Value<String> effortTag;
  final Value<bool> isCompleted;
  final Value<int> rescheduleCount;
  final Value<DateTime?> completedAt;
  final Value<DateTime> createdAt;
  const TodosCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.note = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.priority = const Value.absent(),
    this.effortTag = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.rescheduleCount = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TodosCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.note = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.priority = const Value.absent(),
    this.effortTag = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.rescheduleCount = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title);
  static Insertable<Todo> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? note,
    Expression<DateTime>? dueDate,
    Expression<DateTime>? reminderTime,
    Expression<int>? priority,
    Expression<String>? effortTag,
    Expression<bool>? isCompleted,
    Expression<int>? rescheduleCount,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (note != null) 'note': note,
      if (dueDate != null) 'due_date': dueDate,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (priority != null) 'priority': priority,
      if (effortTag != null) 'effort_tag': effortTag,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (rescheduleCount != null) 'reschedule_count': rescheduleCount,
      if (completedAt != null) 'completed_at': completedAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TodosCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String?>? note,
    Value<DateTime?>? dueDate,
    Value<DateTime?>? reminderTime,
    Value<int>? priority,
    Value<String>? effortTag,
    Value<bool>? isCompleted,
    Value<int>? rescheduleCount,
    Value<DateTime?>? completedAt,
    Value<DateTime>? createdAt,
  }) {
    return TodosCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      dueDate: dueDate ?? this.dueDate,
      reminderTime: reminderTime ?? this.reminderTime,
      priority: priority ?? this.priority,
      effortTag: effortTag ?? this.effortTag,
      isCompleted: isCompleted ?? this.isCompleted,
      rescheduleCount: rescheduleCount ?? this.rescheduleCount,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<DateTime>(reminderTime.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (effortTag.present) {
      map['effort_tag'] = Variable<String>(effortTag.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (rescheduleCount.present) {
      map['reschedule_count'] = Variable<int>(rescheduleCount.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TodosCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('dueDate: $dueDate, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('priority: $priority, ')
          ..write('effortTag: $effortTag, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('rescheduleCount: $rescheduleCount, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MoodCheckinsTable extends MoodCheckins
    with TableInfo<$MoodCheckinsTable, MoodCheckin> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoodCheckinsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _moodCodeMeta = const VerificationMeta(
    'moodCode',
  );
  @override
  late final GeneratedColumn<String> moodCode = GeneratedColumn<String>(
    'mood_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, moodCode, note, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mood_checkins';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoodCheckin> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mood_code')) {
      context.handle(
        _moodCodeMeta,
        moodCode.isAcceptableOrUnknown(data['mood_code']!, _moodCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_moodCodeMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoodCheckin map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoodCheckin(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      moodCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood_code'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MoodCheckinsTable createAlias(String alias) {
    return $MoodCheckinsTable(attachedDatabase, alias);
  }
}

class MoodCheckin extends DataClass implements Insertable<MoodCheckin> {
  final int id;
  final String moodCode;
  final String? note;
  final DateTime createdAt;
  const MoodCheckin({
    required this.id,
    required this.moodCode,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['mood_code'] = Variable<String>(moodCode);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MoodCheckinsCompanion toCompanion(bool nullToAbsent) {
    return MoodCheckinsCompanion(
      id: Value(id),
      moodCode: Value(moodCode),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory MoodCheckin.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoodCheckin(
      id: serializer.fromJson<int>(json['id']),
      moodCode: serializer.fromJson<String>(json['moodCode']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'moodCode': serializer.toJson<String>(moodCode),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MoodCheckin copyWith({
    int? id,
    String? moodCode,
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => MoodCheckin(
    id: id ?? this.id,
    moodCode: moodCode ?? this.moodCode,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  MoodCheckin copyWithCompanion(MoodCheckinsCompanion data) {
    return MoodCheckin(
      id: data.id.present ? data.id.value : this.id,
      moodCode: data.moodCode.present ? data.moodCode.value : this.moodCode,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoodCheckin(')
          ..write('id: $id, ')
          ..write('moodCode: $moodCode, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, moodCode, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoodCheckin &&
          other.id == this.id &&
          other.moodCode == this.moodCode &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class MoodCheckinsCompanion extends UpdateCompanion<MoodCheckin> {
  final Value<int> id;
  final Value<String> moodCode;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  const MoodCheckinsCompanion({
    this.id = const Value.absent(),
    this.moodCode = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MoodCheckinsCompanion.insert({
    this.id = const Value.absent(),
    required String moodCode,
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : moodCode = Value(moodCode);
  static Insertable<MoodCheckin> custom({
    Expression<int>? id,
    Expression<String>? moodCode,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (moodCode != null) 'mood_code': moodCode,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MoodCheckinsCompanion copyWith({
    Value<int>? id,
    Value<String>? moodCode,
    Value<String?>? note,
    Value<DateTime>? createdAt,
  }) {
    return MoodCheckinsCompanion(
      id: id ?? this.id,
      moodCode: moodCode ?? this.moodCode,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (moodCode.present) {
      map['mood_code'] = Variable<String>(moodCode.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoodCheckinsCompanion(')
          ..write('id: $id, ')
          ..write('moodCode: $moodCode, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PersonalBaselinesTable extends PersonalBaselines
    with TableInfo<$PersonalBaselinesTable, PersonalBaseline> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalBaselinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _metricKeyMeta = const VerificationMeta(
    'metricKey',
  );
  @override
  late final GeneratedColumn<String> metricKey = GeneratedColumn<String>(
    'metric_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emaValueMeta = const VerificationMeta(
    'emaValue',
  );
  @override
  late final GeneratedColumn<double> emaValue = GeneratedColumn<double>(
    'ema_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sampleCountMeta = const VerificationMeta(
    'sampleCount',
  );
  @override
  late final GeneratedColumn<int> sampleCount = GeneratedColumn<int>(
    'sample_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    metricKey,
    emaValue,
    sampleCount,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_baselines';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalBaseline> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('metric_key')) {
      context.handle(
        _metricKeyMeta,
        metricKey.isAcceptableOrUnknown(data['metric_key']!, _metricKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_metricKeyMeta);
    }
    if (data.containsKey('ema_value')) {
      context.handle(
        _emaValueMeta,
        emaValue.isAcceptableOrUnknown(data['ema_value']!, _emaValueMeta),
      );
    } else if (isInserting) {
      context.missing(_emaValueMeta);
    }
    if (data.containsKey('sample_count')) {
      context.handle(
        _sampleCountMeta,
        sampleCount.isAcceptableOrUnknown(
          data['sample_count']!,
          _sampleCountMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {metricKey};
  @override
  PersonalBaseline map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalBaseline(
      metricKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric_key'],
      )!,
      emaValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ema_value'],
      )!,
      sampleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_count'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PersonalBaselinesTable createAlias(String alias) {
    return $PersonalBaselinesTable(attachedDatabase, alias);
  }
}

class PersonalBaseline extends DataClass
    implements Insertable<PersonalBaseline> {
  final String metricKey;
  final double emaValue;
  final int sampleCount;
  final DateTime updatedAt;
  const PersonalBaseline({
    required this.metricKey,
    required this.emaValue,
    required this.sampleCount,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['metric_key'] = Variable<String>(metricKey);
    map['ema_value'] = Variable<double>(emaValue);
    map['sample_count'] = Variable<int>(sampleCount);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PersonalBaselinesCompanion toCompanion(bool nullToAbsent) {
    return PersonalBaselinesCompanion(
      metricKey: Value(metricKey),
      emaValue: Value(emaValue),
      sampleCount: Value(sampleCount),
      updatedAt: Value(updatedAt),
    );
  }

  factory PersonalBaseline.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalBaseline(
      metricKey: serializer.fromJson<String>(json['metricKey']),
      emaValue: serializer.fromJson<double>(json['emaValue']),
      sampleCount: serializer.fromJson<int>(json['sampleCount']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'metricKey': serializer.toJson<String>(metricKey),
      'emaValue': serializer.toJson<double>(emaValue),
      'sampleCount': serializer.toJson<int>(sampleCount),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PersonalBaseline copyWith({
    String? metricKey,
    double? emaValue,
    int? sampleCount,
    DateTime? updatedAt,
  }) => PersonalBaseline(
    metricKey: metricKey ?? this.metricKey,
    emaValue: emaValue ?? this.emaValue,
    sampleCount: sampleCount ?? this.sampleCount,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PersonalBaseline copyWithCompanion(PersonalBaselinesCompanion data) {
    return PersonalBaseline(
      metricKey: data.metricKey.present ? data.metricKey.value : this.metricKey,
      emaValue: data.emaValue.present ? data.emaValue.value : this.emaValue,
      sampleCount: data.sampleCount.present
          ? data.sampleCount.value
          : this.sampleCount,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalBaseline(')
          ..write('metricKey: $metricKey, ')
          ..write('emaValue: $emaValue, ')
          ..write('sampleCount: $sampleCount, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(metricKey, emaValue, sampleCount, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalBaseline &&
          other.metricKey == this.metricKey &&
          other.emaValue == this.emaValue &&
          other.sampleCount == this.sampleCount &&
          other.updatedAt == this.updatedAt);
}

class PersonalBaselinesCompanion extends UpdateCompanion<PersonalBaseline> {
  final Value<String> metricKey;
  final Value<double> emaValue;
  final Value<int> sampleCount;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PersonalBaselinesCompanion({
    this.metricKey = const Value.absent(),
    this.emaValue = const Value.absent(),
    this.sampleCount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonalBaselinesCompanion.insert({
    required String metricKey,
    required double emaValue,
    this.sampleCount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : metricKey = Value(metricKey),
       emaValue = Value(emaValue);
  static Insertable<PersonalBaseline> custom({
    Expression<String>? metricKey,
    Expression<double>? emaValue,
    Expression<int>? sampleCount,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (metricKey != null) 'metric_key': metricKey,
      if (emaValue != null) 'ema_value': emaValue,
      if (sampleCount != null) 'sample_count': sampleCount,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonalBaselinesCompanion copyWith({
    Value<String>? metricKey,
    Value<double>? emaValue,
    Value<int>? sampleCount,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PersonalBaselinesCompanion(
      metricKey: metricKey ?? this.metricKey,
      emaValue: emaValue ?? this.emaValue,
      sampleCount: sampleCount ?? this.sampleCount,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (metricKey.present) {
      map['metric_key'] = Variable<String>(metricKey.value);
    }
    if (emaValue.present) {
      map['ema_value'] = Variable<double>(emaValue.value);
    }
    if (sampleCount.present) {
      map['sample_count'] = Variable<int>(sampleCount.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalBaselinesCompanion(')
          ..write('metricKey: $metricKey, ')
          ..write('emaValue: $emaValue, ')
          ..write('sampleCount: $sampleCount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BehavioralEventsTable extends BehavioralEvents
    with TableInfo<$BehavioralEventsTable, BehavioralEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BehavioralEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreDeltaMeta = const VerificationMeta(
    'scoreDelta',
  );
  @override
  late final GeneratedColumn<int> scoreDelta = GeneratedColumn<int>(
    'score_delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _contextJsonMeta = const VerificationMeta(
    'contextJson',
  );
  @override
  late final GeneratedColumn<String> contextJson = GeneratedColumn<String>(
    'context_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventType,
    scoreDelta,
    contextJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'behavioral_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<BehavioralEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('score_delta')) {
      context.handle(
        _scoreDeltaMeta,
        scoreDelta.isAcceptableOrUnknown(data['score_delta']!, _scoreDeltaMeta),
      );
    }
    if (data.containsKey('context_json')) {
      context.handle(
        _contextJsonMeta,
        contextJson.isAcceptableOrUnknown(
          data['context_json']!,
          _contextJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BehavioralEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BehavioralEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      scoreDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score_delta'],
      )!,
      contextJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BehavioralEventsTable createAlias(String alias) {
    return $BehavioralEventsTable(attachedDatabase, alias);
  }
}

class BehavioralEvent extends DataClass implements Insertable<BehavioralEvent> {
  final int id;
  final String eventType;
  final int scoreDelta;
  final String? contextJson;
  final DateTime createdAt;
  const BehavioralEvent({
    required this.id,
    required this.eventType,
    required this.scoreDelta,
    this.contextJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event_type'] = Variable<String>(eventType);
    map['score_delta'] = Variable<int>(scoreDelta);
    if (!nullToAbsent || contextJson != null) {
      map['context_json'] = Variable<String>(contextJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BehavioralEventsCompanion toCompanion(bool nullToAbsent) {
    return BehavioralEventsCompanion(
      id: Value(id),
      eventType: Value(eventType),
      scoreDelta: Value(scoreDelta),
      contextJson: contextJson == null && nullToAbsent
          ? const Value.absent()
          : Value(contextJson),
      createdAt: Value(createdAt),
    );
  }

  factory BehavioralEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BehavioralEvent(
      id: serializer.fromJson<int>(json['id']),
      eventType: serializer.fromJson<String>(json['eventType']),
      scoreDelta: serializer.fromJson<int>(json['scoreDelta']),
      contextJson: serializer.fromJson<String?>(json['contextJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'eventType': serializer.toJson<String>(eventType),
      'scoreDelta': serializer.toJson<int>(scoreDelta),
      'contextJson': serializer.toJson<String?>(contextJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BehavioralEvent copyWith({
    int? id,
    String? eventType,
    int? scoreDelta,
    Value<String?> contextJson = const Value.absent(),
    DateTime? createdAt,
  }) => BehavioralEvent(
    id: id ?? this.id,
    eventType: eventType ?? this.eventType,
    scoreDelta: scoreDelta ?? this.scoreDelta,
    contextJson: contextJson.present ? contextJson.value : this.contextJson,
    createdAt: createdAt ?? this.createdAt,
  );
  BehavioralEvent copyWithCompanion(BehavioralEventsCompanion data) {
    return BehavioralEvent(
      id: data.id.present ? data.id.value : this.id,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      scoreDelta: data.scoreDelta.present
          ? data.scoreDelta.value
          : this.scoreDelta,
      contextJson: data.contextJson.present
          ? data.contextJson.value
          : this.contextJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BehavioralEvent(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('scoreDelta: $scoreDelta, ')
          ..write('contextJson: $contextJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, eventType, scoreDelta, contextJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BehavioralEvent &&
          other.id == this.id &&
          other.eventType == this.eventType &&
          other.scoreDelta == this.scoreDelta &&
          other.contextJson == this.contextJson &&
          other.createdAt == this.createdAt);
}

class BehavioralEventsCompanion extends UpdateCompanion<BehavioralEvent> {
  final Value<int> id;
  final Value<String> eventType;
  final Value<int> scoreDelta;
  final Value<String?> contextJson;
  final Value<DateTime> createdAt;
  const BehavioralEventsCompanion({
    this.id = const Value.absent(),
    this.eventType = const Value.absent(),
    this.scoreDelta = const Value.absent(),
    this.contextJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BehavioralEventsCompanion.insert({
    this.id = const Value.absent(),
    required String eventType,
    this.scoreDelta = const Value.absent(),
    this.contextJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : eventType = Value(eventType);
  static Insertable<BehavioralEvent> custom({
    Expression<int>? id,
    Expression<String>? eventType,
    Expression<int>? scoreDelta,
    Expression<String>? contextJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventType != null) 'event_type': eventType,
      if (scoreDelta != null) 'score_delta': scoreDelta,
      if (contextJson != null) 'context_json': contextJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BehavioralEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? eventType,
    Value<int>? scoreDelta,
    Value<String?>? contextJson,
    Value<DateTime>? createdAt,
  }) {
    return BehavioralEventsCompanion(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      scoreDelta: scoreDelta ?? this.scoreDelta,
      contextJson: contextJson ?? this.contextJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (scoreDelta.present) {
      map['score_delta'] = Variable<int>(scoreDelta.value);
    }
    if (contextJson.present) {
      map['context_json'] = Variable<String>(contextJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BehavioralEventsCompanion(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('scoreDelta: $scoreDelta, ')
          ..write('contextJson: $contextJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CompanionInteractionsTable extends CompanionInteractions
    with TableInfo<$CompanionInteractionsTable, CompanionInteraction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompanionInteractionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _personaIdMeta = const VerificationMeta(
    'personaId',
  );
  @override
  late final GeneratedColumn<String> personaId = GeneratedColumn<String>(
    'persona_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerReasonMeta = const VerificationMeta(
    'triggerReason',
  );
  @override
  late final GeneratedColumn<String> triggerReason = GeneratedColumn<String>(
    'trigger_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageKeyMeta = const VerificationMeta(
    'messageKey',
  );
  @override
  late final GeneratedColumn<String> messageKey = GeneratedColumn<String>(
    'message_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deliveryModeMeta = const VerificationMeta(
    'deliveryMode',
  );
  @override
  late final GeneratedColumn<String> deliveryMode = GeneratedColumn<String>(
    'delivery_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hourBucketMeta = const VerificationMeta(
    'hourBucket',
  );
  @override
  late final GeneratedColumn<int> hourBucket = GeneratedColumn<int>(
    'hour_bucket',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatigueScoreMeta = const VerificationMeta(
    'fatigueScore',
  );
  @override
  late final GeneratedColumn<int> fatigueScore = GeneratedColumn<int>(
    'fatigue_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _feedbackMeta = const VerificationMeta(
    'feedback',
  );
  @override
  late final GeneratedColumn<String> feedback = GeneratedColumn<String>(
    'feedback',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _shownAtMeta = const VerificationMeta(
    'shownAt',
  );
  @override
  late final GeneratedColumn<DateTime> shownAt = GeneratedColumn<DateTime>(
    'shown_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personaId,
    triggerReason,
    messageKey,
    deliveryMode,
    hourBucket,
    fatigueScore,
    feedback,
    explanation,
    shownAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'companion_interactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompanionInteraction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('persona_id')) {
      context.handle(
        _personaIdMeta,
        personaId.isAcceptableOrUnknown(data['persona_id']!, _personaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personaIdMeta);
    }
    if (data.containsKey('trigger_reason')) {
      context.handle(
        _triggerReasonMeta,
        triggerReason.isAcceptableOrUnknown(
          data['trigger_reason']!,
          _triggerReasonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_triggerReasonMeta);
    }
    if (data.containsKey('message_key')) {
      context.handle(
        _messageKeyMeta,
        messageKey.isAcceptableOrUnknown(data['message_key']!, _messageKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_messageKeyMeta);
    }
    if (data.containsKey('delivery_mode')) {
      context.handle(
        _deliveryModeMeta,
        deliveryMode.isAcceptableOrUnknown(
          data['delivery_mode']!,
          _deliveryModeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deliveryModeMeta);
    }
    if (data.containsKey('hour_bucket')) {
      context.handle(
        _hourBucketMeta,
        hourBucket.isAcceptableOrUnknown(data['hour_bucket']!, _hourBucketMeta),
      );
    } else if (isInserting) {
      context.missing(_hourBucketMeta);
    }
    if (data.containsKey('fatigue_score')) {
      context.handle(
        _fatigueScoreMeta,
        fatigueScore.isAcceptableOrUnknown(
          data['fatigue_score']!,
          _fatigueScoreMeta,
        ),
      );
    }
    if (data.containsKey('feedback')) {
      context.handle(
        _feedbackMeta,
        feedback.isAcceptableOrUnknown(data['feedback']!, _feedbackMeta),
      );
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    }
    if (data.containsKey('shown_at')) {
      context.handle(
        _shownAtMeta,
        shownAt.isAcceptableOrUnknown(data['shown_at']!, _shownAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CompanionInteraction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompanionInteraction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      personaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}persona_id'],
      )!,
      triggerReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger_reason'],
      )!,
      messageKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_key'],
      )!,
      deliveryMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_mode'],
      )!,
      hourBucket: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour_bucket'],
      )!,
      fatigueScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fatigue_score'],
      )!,
      feedback: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feedback'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      )!,
      shownAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}shown_at'],
      )!,
    );
  }

  @override
  $CompanionInteractionsTable createAlias(String alias) {
    return $CompanionInteractionsTable(attachedDatabase, alias);
  }
}

class CompanionInteraction extends DataClass
    implements Insertable<CompanionInteraction> {
  final int id;
  final String personaId;
  final String triggerReason;
  final String messageKey;
  final String deliveryMode;
  final int hourBucket;
  final int fatigueScore;
  final String feedback;
  final String explanation;
  final DateTime shownAt;
  const CompanionInteraction({
    required this.id,
    required this.personaId,
    required this.triggerReason,
    required this.messageKey,
    required this.deliveryMode,
    required this.hourBucket,
    required this.fatigueScore,
    required this.feedback,
    required this.explanation,
    required this.shownAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['persona_id'] = Variable<String>(personaId);
    map['trigger_reason'] = Variable<String>(triggerReason);
    map['message_key'] = Variable<String>(messageKey);
    map['delivery_mode'] = Variable<String>(deliveryMode);
    map['hour_bucket'] = Variable<int>(hourBucket);
    map['fatigue_score'] = Variable<int>(fatigueScore);
    map['feedback'] = Variable<String>(feedback);
    map['explanation'] = Variable<String>(explanation);
    map['shown_at'] = Variable<DateTime>(shownAt);
    return map;
  }

  CompanionInteractionsCompanion toCompanion(bool nullToAbsent) {
    return CompanionInteractionsCompanion(
      id: Value(id),
      personaId: Value(personaId),
      triggerReason: Value(triggerReason),
      messageKey: Value(messageKey),
      deliveryMode: Value(deliveryMode),
      hourBucket: Value(hourBucket),
      fatigueScore: Value(fatigueScore),
      feedback: Value(feedback),
      explanation: Value(explanation),
      shownAt: Value(shownAt),
    );
  }

  factory CompanionInteraction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompanionInteraction(
      id: serializer.fromJson<int>(json['id']),
      personaId: serializer.fromJson<String>(json['personaId']),
      triggerReason: serializer.fromJson<String>(json['triggerReason']),
      messageKey: serializer.fromJson<String>(json['messageKey']),
      deliveryMode: serializer.fromJson<String>(json['deliveryMode']),
      hourBucket: serializer.fromJson<int>(json['hourBucket']),
      fatigueScore: serializer.fromJson<int>(json['fatigueScore']),
      feedback: serializer.fromJson<String>(json['feedback']),
      explanation: serializer.fromJson<String>(json['explanation']),
      shownAt: serializer.fromJson<DateTime>(json['shownAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'personaId': serializer.toJson<String>(personaId),
      'triggerReason': serializer.toJson<String>(triggerReason),
      'messageKey': serializer.toJson<String>(messageKey),
      'deliveryMode': serializer.toJson<String>(deliveryMode),
      'hourBucket': serializer.toJson<int>(hourBucket),
      'fatigueScore': serializer.toJson<int>(fatigueScore),
      'feedback': serializer.toJson<String>(feedback),
      'explanation': serializer.toJson<String>(explanation),
      'shownAt': serializer.toJson<DateTime>(shownAt),
    };
  }

  CompanionInteraction copyWith({
    int? id,
    String? personaId,
    String? triggerReason,
    String? messageKey,
    String? deliveryMode,
    int? hourBucket,
    int? fatigueScore,
    String? feedback,
    String? explanation,
    DateTime? shownAt,
  }) => CompanionInteraction(
    id: id ?? this.id,
    personaId: personaId ?? this.personaId,
    triggerReason: triggerReason ?? this.triggerReason,
    messageKey: messageKey ?? this.messageKey,
    deliveryMode: deliveryMode ?? this.deliveryMode,
    hourBucket: hourBucket ?? this.hourBucket,
    fatigueScore: fatigueScore ?? this.fatigueScore,
    feedback: feedback ?? this.feedback,
    explanation: explanation ?? this.explanation,
    shownAt: shownAt ?? this.shownAt,
  );
  CompanionInteraction copyWithCompanion(CompanionInteractionsCompanion data) {
    return CompanionInteraction(
      id: data.id.present ? data.id.value : this.id,
      personaId: data.personaId.present ? data.personaId.value : this.personaId,
      triggerReason: data.triggerReason.present
          ? data.triggerReason.value
          : this.triggerReason,
      messageKey: data.messageKey.present
          ? data.messageKey.value
          : this.messageKey,
      deliveryMode: data.deliveryMode.present
          ? data.deliveryMode.value
          : this.deliveryMode,
      hourBucket: data.hourBucket.present
          ? data.hourBucket.value
          : this.hourBucket,
      fatigueScore: data.fatigueScore.present
          ? data.fatigueScore.value
          : this.fatigueScore,
      feedback: data.feedback.present ? data.feedback.value : this.feedback,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
      shownAt: data.shownAt.present ? data.shownAt.value : this.shownAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompanionInteraction(')
          ..write('id: $id, ')
          ..write('personaId: $personaId, ')
          ..write('triggerReason: $triggerReason, ')
          ..write('messageKey: $messageKey, ')
          ..write('deliveryMode: $deliveryMode, ')
          ..write('hourBucket: $hourBucket, ')
          ..write('fatigueScore: $fatigueScore, ')
          ..write('feedback: $feedback, ')
          ..write('explanation: $explanation, ')
          ..write('shownAt: $shownAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    personaId,
    triggerReason,
    messageKey,
    deliveryMode,
    hourBucket,
    fatigueScore,
    feedback,
    explanation,
    shownAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompanionInteraction &&
          other.id == this.id &&
          other.personaId == this.personaId &&
          other.triggerReason == this.triggerReason &&
          other.messageKey == this.messageKey &&
          other.deliveryMode == this.deliveryMode &&
          other.hourBucket == this.hourBucket &&
          other.fatigueScore == this.fatigueScore &&
          other.feedback == this.feedback &&
          other.explanation == this.explanation &&
          other.shownAt == this.shownAt);
}

class CompanionInteractionsCompanion
    extends UpdateCompanion<CompanionInteraction> {
  final Value<int> id;
  final Value<String> personaId;
  final Value<String> triggerReason;
  final Value<String> messageKey;
  final Value<String> deliveryMode;
  final Value<int> hourBucket;
  final Value<int> fatigueScore;
  final Value<String> feedback;
  final Value<String> explanation;
  final Value<DateTime> shownAt;
  const CompanionInteractionsCompanion({
    this.id = const Value.absent(),
    this.personaId = const Value.absent(),
    this.triggerReason = const Value.absent(),
    this.messageKey = const Value.absent(),
    this.deliveryMode = const Value.absent(),
    this.hourBucket = const Value.absent(),
    this.fatigueScore = const Value.absent(),
    this.feedback = const Value.absent(),
    this.explanation = const Value.absent(),
    this.shownAt = const Value.absent(),
  });
  CompanionInteractionsCompanion.insert({
    this.id = const Value.absent(),
    required String personaId,
    required String triggerReason,
    required String messageKey,
    required String deliveryMode,
    required int hourBucket,
    this.fatigueScore = const Value.absent(),
    this.feedback = const Value.absent(),
    this.explanation = const Value.absent(),
    this.shownAt = const Value.absent(),
  }) : personaId = Value(personaId),
       triggerReason = Value(triggerReason),
       messageKey = Value(messageKey),
       deliveryMode = Value(deliveryMode),
       hourBucket = Value(hourBucket);
  static Insertable<CompanionInteraction> custom({
    Expression<int>? id,
    Expression<String>? personaId,
    Expression<String>? triggerReason,
    Expression<String>? messageKey,
    Expression<String>? deliveryMode,
    Expression<int>? hourBucket,
    Expression<int>? fatigueScore,
    Expression<String>? feedback,
    Expression<String>? explanation,
    Expression<DateTime>? shownAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personaId != null) 'persona_id': personaId,
      if (triggerReason != null) 'trigger_reason': triggerReason,
      if (messageKey != null) 'message_key': messageKey,
      if (deliveryMode != null) 'delivery_mode': deliveryMode,
      if (hourBucket != null) 'hour_bucket': hourBucket,
      if (fatigueScore != null) 'fatigue_score': fatigueScore,
      if (feedback != null) 'feedback': feedback,
      if (explanation != null) 'explanation': explanation,
      if (shownAt != null) 'shown_at': shownAt,
    });
  }

  CompanionInteractionsCompanion copyWith({
    Value<int>? id,
    Value<String>? personaId,
    Value<String>? triggerReason,
    Value<String>? messageKey,
    Value<String>? deliveryMode,
    Value<int>? hourBucket,
    Value<int>? fatigueScore,
    Value<String>? feedback,
    Value<String>? explanation,
    Value<DateTime>? shownAt,
  }) {
    return CompanionInteractionsCompanion(
      id: id ?? this.id,
      personaId: personaId ?? this.personaId,
      triggerReason: triggerReason ?? this.triggerReason,
      messageKey: messageKey ?? this.messageKey,
      deliveryMode: deliveryMode ?? this.deliveryMode,
      hourBucket: hourBucket ?? this.hourBucket,
      fatigueScore: fatigueScore ?? this.fatigueScore,
      feedback: feedback ?? this.feedback,
      explanation: explanation ?? this.explanation,
      shownAt: shownAt ?? this.shownAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (personaId.present) {
      map['persona_id'] = Variable<String>(personaId.value);
    }
    if (triggerReason.present) {
      map['trigger_reason'] = Variable<String>(triggerReason.value);
    }
    if (messageKey.present) {
      map['message_key'] = Variable<String>(messageKey.value);
    }
    if (deliveryMode.present) {
      map['delivery_mode'] = Variable<String>(deliveryMode.value);
    }
    if (hourBucket.present) {
      map['hour_bucket'] = Variable<int>(hourBucket.value);
    }
    if (fatigueScore.present) {
      map['fatigue_score'] = Variable<int>(fatigueScore.value);
    }
    if (feedback.present) {
      map['feedback'] = Variable<String>(feedback.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (shownAt.present) {
      map['shown_at'] = Variable<DateTime>(shownAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompanionInteractionsCompanion(')
          ..write('id: $id, ')
          ..write('personaId: $personaId, ')
          ..write('triggerReason: $triggerReason, ')
          ..write('messageKey: $messageKey, ')
          ..write('deliveryMode: $deliveryMode, ')
          ..write('hourBucket: $hourBucket, ')
          ..write('fatigueScore: $fatigueScore, ')
          ..write('feedback: $feedback, ')
          ..write('explanation: $explanation, ')
          ..write('shownAt: $shownAt')
          ..write(')'))
        .toString();
  }
}

class $InstalledThemesTable extends InstalledThemes
    with TableInfo<$InstalledThemesTable, InstalledTheme> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstalledThemesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isBuiltinMeta = const VerificationMeta(
    'isBuiltin',
  );
  @override
  late final GeneratedColumn<bool> isBuiltin = GeneratedColumn<bool>(
    'is_builtin',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_builtin" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _configJsonMeta = const VerificationMeta(
    'configJson',
  );
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
    'config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDirPathMeta = const VerificationMeta(
    'localDirPath',
  );
  @override
  late final GeneratedColumn<String> localDirPath = GeneratedColumn<String>(
    'local_dir_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<DateTime> installedAt = GeneratedColumn<DateTime>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    isBuiltin,
    isCustom,
    configJson,
    localDirPath,
    installedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installed_themes';
  @override
  VerificationContext validateIntegrity(
    Insertable<InstalledTheme> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_builtin')) {
      context.handle(
        _isBuiltinMeta,
        isBuiltin.isAcceptableOrUnknown(data['is_builtin']!, _isBuiltinMeta),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    if (data.containsKey('config_json')) {
      context.handle(
        _configJsonMeta,
        configJson.isAcceptableOrUnknown(data['config_json']!, _configJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_configJsonMeta);
    }
    if (data.containsKey('local_dir_path')) {
      context.handle(
        _localDirPathMeta,
        localDirPath.isAcceptableOrUnknown(
          data['local_dir_path']!,
          _localDirPathMeta,
        ),
      );
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InstalledTheme map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstalledTheme(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isBuiltin: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_builtin'],
      )!,
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
      configJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_json'],
      )!,
      localDirPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_dir_path'],
      ),
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_at'],
      )!,
    );
  }

  @override
  $InstalledThemesTable createAlias(String alias) {
    return $InstalledThemesTable(attachedDatabase, alias);
  }
}

class InstalledTheme extends DataClass implements Insertable<InstalledTheme> {
  final String id;
  final String name;
  final bool isBuiltin;
  final bool isCustom;
  final String configJson;
  final String? localDirPath;
  final DateTime installedAt;
  const InstalledTheme({
    required this.id,
    required this.name,
    required this.isBuiltin,
    required this.isCustom,
    required this.configJson,
    this.localDirPath,
    required this.installedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['is_builtin'] = Variable<bool>(isBuiltin);
    map['is_custom'] = Variable<bool>(isCustom);
    map['config_json'] = Variable<String>(configJson);
    if (!nullToAbsent || localDirPath != null) {
      map['local_dir_path'] = Variable<String>(localDirPath);
    }
    map['installed_at'] = Variable<DateTime>(installedAt);
    return map;
  }

  InstalledThemesCompanion toCompanion(bool nullToAbsent) {
    return InstalledThemesCompanion(
      id: Value(id),
      name: Value(name),
      isBuiltin: Value(isBuiltin),
      isCustom: Value(isCustom),
      configJson: Value(configJson),
      localDirPath: localDirPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localDirPath),
      installedAt: Value(installedAt),
    );
  }

  factory InstalledTheme.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstalledTheme(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isBuiltin: serializer.fromJson<bool>(json['isBuiltin']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      configJson: serializer.fromJson<String>(json['configJson']),
      localDirPath: serializer.fromJson<String?>(json['localDirPath']),
      installedAt: serializer.fromJson<DateTime>(json['installedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'isBuiltin': serializer.toJson<bool>(isBuiltin),
      'isCustom': serializer.toJson<bool>(isCustom),
      'configJson': serializer.toJson<String>(configJson),
      'localDirPath': serializer.toJson<String?>(localDirPath),
      'installedAt': serializer.toJson<DateTime>(installedAt),
    };
  }

  InstalledTheme copyWith({
    String? id,
    String? name,
    bool? isBuiltin,
    bool? isCustom,
    String? configJson,
    Value<String?> localDirPath = const Value.absent(),
    DateTime? installedAt,
  }) => InstalledTheme(
    id: id ?? this.id,
    name: name ?? this.name,
    isBuiltin: isBuiltin ?? this.isBuiltin,
    isCustom: isCustom ?? this.isCustom,
    configJson: configJson ?? this.configJson,
    localDirPath: localDirPath.present ? localDirPath.value : this.localDirPath,
    installedAt: installedAt ?? this.installedAt,
  );
  InstalledTheme copyWithCompanion(InstalledThemesCompanion data) {
    return InstalledTheme(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isBuiltin: data.isBuiltin.present ? data.isBuiltin.value : this.isBuiltin,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      configJson: data.configJson.present
          ? data.configJson.value
          : this.configJson,
      localDirPath: data.localDirPath.present
          ? data.localDirPath.value
          : this.localDirPath,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstalledTheme(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isBuiltin: $isBuiltin, ')
          ..write('isCustom: $isCustom, ')
          ..write('configJson: $configJson, ')
          ..write('localDirPath: $localDirPath, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    isBuiltin,
    isCustom,
    configJson,
    localDirPath,
    installedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstalledTheme &&
          other.id == this.id &&
          other.name == this.name &&
          other.isBuiltin == this.isBuiltin &&
          other.isCustom == this.isCustom &&
          other.configJson == this.configJson &&
          other.localDirPath == this.localDirPath &&
          other.installedAt == this.installedAt);
}

class InstalledThemesCompanion extends UpdateCompanion<InstalledTheme> {
  final Value<String> id;
  final Value<String> name;
  final Value<bool> isBuiltin;
  final Value<bool> isCustom;
  final Value<String> configJson;
  final Value<String?> localDirPath;
  final Value<DateTime> installedAt;
  final Value<int> rowid;
  const InstalledThemesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isBuiltin = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.configJson = const Value.absent(),
    this.localDirPath = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstalledThemesCompanion.insert({
    required String id,
    required String name,
    this.isBuiltin = const Value.absent(),
    this.isCustom = const Value.absent(),
    required String configJson,
    this.localDirPath = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       configJson = Value(configJson);
  static Insertable<InstalledTheme> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? isBuiltin,
    Expression<bool>? isCustom,
    Expression<String>? configJson,
    Expression<String>? localDirPath,
    Expression<DateTime>? installedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isBuiltin != null) 'is_builtin': isBuiltin,
      if (isCustom != null) 'is_custom': isCustom,
      if (configJson != null) 'config_json': configJson,
      if (localDirPath != null) 'local_dir_path': localDirPath,
      if (installedAt != null) 'installed_at': installedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstalledThemesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<bool>? isBuiltin,
    Value<bool>? isCustom,
    Value<String>? configJson,
    Value<String?>? localDirPath,
    Value<DateTime>? installedAt,
    Value<int>? rowid,
  }) {
    return InstalledThemesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isBuiltin: isBuiltin ?? this.isBuiltin,
      isCustom: isCustom ?? this.isCustom,
      configJson: configJson ?? this.configJson,
      localDirPath: localDirPath ?? this.localDirPath,
      installedAt: installedAt ?? this.installedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isBuiltin.present) {
      map['is_builtin'] = Variable<bool>(isBuiltin.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (localDirPath.present) {
      map['local_dir_path'] = Variable<String>(localDirPath.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<DateTime>(installedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstalledThemesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isBuiltin: $isBuiltin, ')
          ..write('isCustom: $isCustom, ')
          ..write('configJson: $configJson, ')
          ..write('localDirPath: $localDirPath, ')
          ..write('installedAt: $installedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InstalledPersonasTable extends InstalledPersonas
    with TableInfo<$InstalledPersonasTable, InstalledPersona> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstalledPersonasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleTypeMeta = const VerificationMeta(
    'roleType',
  );
  @override
  late final GeneratedColumn<String> roleType = GeneratedColumn<String>(
    'role_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voiceGenderMeta = const VerificationMeta(
    'voiceGender',
  );
  @override
  late final GeneratedColumn<String> voiceGender = GeneratedColumn<String>(
    'voice_gender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('vi'),
  );
  static const VerificationMeta _isBuiltinMeta = const VerificationMeta(
    'isBuiltin',
  );
  @override
  late final GeneratedColumn<bool> isBuiltin = GeneratedColumn<bool>(
    'is_builtin',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_builtin" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _configJsonMeta = const VerificationMeta(
    'configJson',
  );
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
    'config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDirPathMeta = const VerificationMeta(
    'localDirPath',
  );
  @override
  late final GeneratedColumn<String> localDirPath = GeneratedColumn<String>(
    'local_dir_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<DateTime> installedAt = GeneratedColumn<DateTime>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    roleType,
    voiceGender,
    languageCode,
    isBuiltin,
    configJson,
    localDirPath,
    installedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installed_personas';
  @override
  VerificationContext validateIntegrity(
    Insertable<InstalledPersona> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('role_type')) {
      context.handle(
        _roleTypeMeta,
        roleType.isAcceptableOrUnknown(data['role_type']!, _roleTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_roleTypeMeta);
    }
    if (data.containsKey('voice_gender')) {
      context.handle(
        _voiceGenderMeta,
        voiceGender.isAcceptableOrUnknown(
          data['voice_gender']!,
          _voiceGenderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_voiceGenderMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    }
    if (data.containsKey('is_builtin')) {
      context.handle(
        _isBuiltinMeta,
        isBuiltin.isAcceptableOrUnknown(data['is_builtin']!, _isBuiltinMeta),
      );
    }
    if (data.containsKey('config_json')) {
      context.handle(
        _configJsonMeta,
        configJson.isAcceptableOrUnknown(data['config_json']!, _configJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_configJsonMeta);
    }
    if (data.containsKey('local_dir_path')) {
      context.handle(
        _localDirPathMeta,
        localDirPath.isAcceptableOrUnknown(
          data['local_dir_path']!,
          _localDirPathMeta,
        ),
      );
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InstalledPersona map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstalledPersona(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      roleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role_type'],
      )!,
      voiceGender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_gender'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      isBuiltin: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_builtin'],
      )!,
      configJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_json'],
      )!,
      localDirPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_dir_path'],
      ),
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_at'],
      )!,
    );
  }

  @override
  $InstalledPersonasTable createAlias(String alias) {
    return $InstalledPersonasTable(attachedDatabase, alias);
  }
}

class InstalledPersona extends DataClass
    implements Insertable<InstalledPersona> {
  final String id;
  final String name;
  final String roleType;
  final String voiceGender;
  final String languageCode;
  final bool isBuiltin;
  final String configJson;
  final String? localDirPath;
  final DateTime installedAt;
  const InstalledPersona({
    required this.id,
    required this.name,
    required this.roleType,
    required this.voiceGender,
    required this.languageCode,
    required this.isBuiltin,
    required this.configJson,
    this.localDirPath,
    required this.installedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['role_type'] = Variable<String>(roleType);
    map['voice_gender'] = Variable<String>(voiceGender);
    map['language_code'] = Variable<String>(languageCode);
    map['is_builtin'] = Variable<bool>(isBuiltin);
    map['config_json'] = Variable<String>(configJson);
    if (!nullToAbsent || localDirPath != null) {
      map['local_dir_path'] = Variable<String>(localDirPath);
    }
    map['installed_at'] = Variable<DateTime>(installedAt);
    return map;
  }

  InstalledPersonasCompanion toCompanion(bool nullToAbsent) {
    return InstalledPersonasCompanion(
      id: Value(id),
      name: Value(name),
      roleType: Value(roleType),
      voiceGender: Value(voiceGender),
      languageCode: Value(languageCode),
      isBuiltin: Value(isBuiltin),
      configJson: Value(configJson),
      localDirPath: localDirPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localDirPath),
      installedAt: Value(installedAt),
    );
  }

  factory InstalledPersona.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstalledPersona(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      roleType: serializer.fromJson<String>(json['roleType']),
      voiceGender: serializer.fromJson<String>(json['voiceGender']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      isBuiltin: serializer.fromJson<bool>(json['isBuiltin']),
      configJson: serializer.fromJson<String>(json['configJson']),
      localDirPath: serializer.fromJson<String?>(json['localDirPath']),
      installedAt: serializer.fromJson<DateTime>(json['installedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'roleType': serializer.toJson<String>(roleType),
      'voiceGender': serializer.toJson<String>(voiceGender),
      'languageCode': serializer.toJson<String>(languageCode),
      'isBuiltin': serializer.toJson<bool>(isBuiltin),
      'configJson': serializer.toJson<String>(configJson),
      'localDirPath': serializer.toJson<String?>(localDirPath),
      'installedAt': serializer.toJson<DateTime>(installedAt),
    };
  }

  InstalledPersona copyWith({
    String? id,
    String? name,
    String? roleType,
    String? voiceGender,
    String? languageCode,
    bool? isBuiltin,
    String? configJson,
    Value<String?> localDirPath = const Value.absent(),
    DateTime? installedAt,
  }) => InstalledPersona(
    id: id ?? this.id,
    name: name ?? this.name,
    roleType: roleType ?? this.roleType,
    voiceGender: voiceGender ?? this.voiceGender,
    languageCode: languageCode ?? this.languageCode,
    isBuiltin: isBuiltin ?? this.isBuiltin,
    configJson: configJson ?? this.configJson,
    localDirPath: localDirPath.present ? localDirPath.value : this.localDirPath,
    installedAt: installedAt ?? this.installedAt,
  );
  InstalledPersona copyWithCompanion(InstalledPersonasCompanion data) {
    return InstalledPersona(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      roleType: data.roleType.present ? data.roleType.value : this.roleType,
      voiceGender: data.voiceGender.present
          ? data.voiceGender.value
          : this.voiceGender,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      isBuiltin: data.isBuiltin.present ? data.isBuiltin.value : this.isBuiltin,
      configJson: data.configJson.present
          ? data.configJson.value
          : this.configJson,
      localDirPath: data.localDirPath.present
          ? data.localDirPath.value
          : this.localDirPath,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstalledPersona(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('roleType: $roleType, ')
          ..write('voiceGender: $voiceGender, ')
          ..write('languageCode: $languageCode, ')
          ..write('isBuiltin: $isBuiltin, ')
          ..write('configJson: $configJson, ')
          ..write('localDirPath: $localDirPath, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    roleType,
    voiceGender,
    languageCode,
    isBuiltin,
    configJson,
    localDirPath,
    installedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstalledPersona &&
          other.id == this.id &&
          other.name == this.name &&
          other.roleType == this.roleType &&
          other.voiceGender == this.voiceGender &&
          other.languageCode == this.languageCode &&
          other.isBuiltin == this.isBuiltin &&
          other.configJson == this.configJson &&
          other.localDirPath == this.localDirPath &&
          other.installedAt == this.installedAt);
}

class InstalledPersonasCompanion extends UpdateCompanion<InstalledPersona> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> roleType;
  final Value<String> voiceGender;
  final Value<String> languageCode;
  final Value<bool> isBuiltin;
  final Value<String> configJson;
  final Value<String?> localDirPath;
  final Value<DateTime> installedAt;
  final Value<int> rowid;
  const InstalledPersonasCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.roleType = const Value.absent(),
    this.voiceGender = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.isBuiltin = const Value.absent(),
    this.configJson = const Value.absent(),
    this.localDirPath = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstalledPersonasCompanion.insert({
    required String id,
    required String name,
    required String roleType,
    required String voiceGender,
    this.languageCode = const Value.absent(),
    this.isBuiltin = const Value.absent(),
    required String configJson,
    this.localDirPath = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       roleType = Value(roleType),
       voiceGender = Value(voiceGender),
       configJson = Value(configJson);
  static Insertable<InstalledPersona> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? roleType,
    Expression<String>? voiceGender,
    Expression<String>? languageCode,
    Expression<bool>? isBuiltin,
    Expression<String>? configJson,
    Expression<String>? localDirPath,
    Expression<DateTime>? installedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (roleType != null) 'role_type': roleType,
      if (voiceGender != null) 'voice_gender': voiceGender,
      if (languageCode != null) 'language_code': languageCode,
      if (isBuiltin != null) 'is_builtin': isBuiltin,
      if (configJson != null) 'config_json': configJson,
      if (localDirPath != null) 'local_dir_path': localDirPath,
      if (installedAt != null) 'installed_at': installedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstalledPersonasCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? roleType,
    Value<String>? voiceGender,
    Value<String>? languageCode,
    Value<bool>? isBuiltin,
    Value<String>? configJson,
    Value<String?>? localDirPath,
    Value<DateTime>? installedAt,
    Value<int>? rowid,
  }) {
    return InstalledPersonasCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      roleType: roleType ?? this.roleType,
      voiceGender: voiceGender ?? this.voiceGender,
      languageCode: languageCode ?? this.languageCode,
      isBuiltin: isBuiltin ?? this.isBuiltin,
      configJson: configJson ?? this.configJson,
      localDirPath: localDirPath ?? this.localDirPath,
      installedAt: installedAt ?? this.installedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (roleType.present) {
      map['role_type'] = Variable<String>(roleType.value);
    }
    if (voiceGender.present) {
      map['voice_gender'] = Variable<String>(voiceGender.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (isBuiltin.present) {
      map['is_builtin'] = Variable<bool>(isBuiltin.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (localDirPath.present) {
      map['local_dir_path'] = Variable<String>(localDirPath.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<DateTime>(installedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstalledPersonasCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('roleType: $roleType, ')
          ..write('voiceGender: $voiceGender, ')
          ..write('languageCode: $languageCode, ')
          ..write('isBuiltin: $isBuiltin, ')
          ..write('configJson: $configJson, ')
          ..write('localDirPath: $localDirPath, ')
          ..write('installedAt: $installedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InstalledPetsTable extends InstalledPets
    with TableInfo<$InstalledPetsTable, InstalledPet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstalledPetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isBuiltinMeta = const VerificationMeta(
    'isBuiltin',
  );
  @override
  late final GeneratedColumn<bool> isBuiltin = GeneratedColumn<bool>(
    'is_builtin',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_builtin" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _configJsonMeta = const VerificationMeta(
    'configJson',
  );
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
    'config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDirPathMeta = const VerificationMeta(
    'localDirPath',
  );
  @override
  late final GeneratedColumn<String> localDirPath = GeneratedColumn<String>(
    'local_dir_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<DateTime> installedAt = GeneratedColumn<DateTime>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    isBuiltin,
    isCustom,
    configJson,
    localDirPath,
    installedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installed_pets';
  @override
  VerificationContext validateIntegrity(
    Insertable<InstalledPet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_builtin')) {
      context.handle(
        _isBuiltinMeta,
        isBuiltin.isAcceptableOrUnknown(data['is_builtin']!, _isBuiltinMeta),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    if (data.containsKey('config_json')) {
      context.handle(
        _configJsonMeta,
        configJson.isAcceptableOrUnknown(data['config_json']!, _configJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_configJsonMeta);
    }
    if (data.containsKey('local_dir_path')) {
      context.handle(
        _localDirPathMeta,
        localDirPath.isAcceptableOrUnknown(
          data['local_dir_path']!,
          _localDirPathMeta,
        ),
      );
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InstalledPet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstalledPet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isBuiltin: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_builtin'],
      )!,
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
      configJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_json'],
      )!,
      localDirPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_dir_path'],
      ),
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_at'],
      )!,
    );
  }

  @override
  $InstalledPetsTable createAlias(String alias) {
    return $InstalledPetsTable(attachedDatabase, alias);
  }
}

class InstalledPet extends DataClass implements Insertable<InstalledPet> {
  final String id;
  final String name;
  final bool isBuiltin;
  final bool isCustom;
  final String configJson;
  final String? localDirPath;
  final DateTime installedAt;
  const InstalledPet({
    required this.id,
    required this.name,
    required this.isBuiltin,
    required this.isCustom,
    required this.configJson,
    this.localDirPath,
    required this.installedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['is_builtin'] = Variable<bool>(isBuiltin);
    map['is_custom'] = Variable<bool>(isCustom);
    map['config_json'] = Variable<String>(configJson);
    if (!nullToAbsent || localDirPath != null) {
      map['local_dir_path'] = Variable<String>(localDirPath);
    }
    map['installed_at'] = Variable<DateTime>(installedAt);
    return map;
  }

  InstalledPetsCompanion toCompanion(bool nullToAbsent) {
    return InstalledPetsCompanion(
      id: Value(id),
      name: Value(name),
      isBuiltin: Value(isBuiltin),
      isCustom: Value(isCustom),
      configJson: Value(configJson),
      localDirPath: localDirPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localDirPath),
      installedAt: Value(installedAt),
    );
  }

  factory InstalledPet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstalledPet(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isBuiltin: serializer.fromJson<bool>(json['isBuiltin']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      configJson: serializer.fromJson<String>(json['configJson']),
      localDirPath: serializer.fromJson<String?>(json['localDirPath']),
      installedAt: serializer.fromJson<DateTime>(json['installedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'isBuiltin': serializer.toJson<bool>(isBuiltin),
      'isCustom': serializer.toJson<bool>(isCustom),
      'configJson': serializer.toJson<String>(configJson),
      'localDirPath': serializer.toJson<String?>(localDirPath),
      'installedAt': serializer.toJson<DateTime>(installedAt),
    };
  }

  InstalledPet copyWith({
    String? id,
    String? name,
    bool? isBuiltin,
    bool? isCustom,
    String? configJson,
    Value<String?> localDirPath = const Value.absent(),
    DateTime? installedAt,
  }) => InstalledPet(
    id: id ?? this.id,
    name: name ?? this.name,
    isBuiltin: isBuiltin ?? this.isBuiltin,
    isCustom: isCustom ?? this.isCustom,
    configJson: configJson ?? this.configJson,
    localDirPath: localDirPath.present ? localDirPath.value : this.localDirPath,
    installedAt: installedAt ?? this.installedAt,
  );
  InstalledPet copyWithCompanion(InstalledPetsCompanion data) {
    return InstalledPet(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isBuiltin: data.isBuiltin.present ? data.isBuiltin.value : this.isBuiltin,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      configJson: data.configJson.present
          ? data.configJson.value
          : this.configJson,
      localDirPath: data.localDirPath.present
          ? data.localDirPath.value
          : this.localDirPath,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstalledPet(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isBuiltin: $isBuiltin, ')
          ..write('isCustom: $isCustom, ')
          ..write('configJson: $configJson, ')
          ..write('localDirPath: $localDirPath, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    isBuiltin,
    isCustom,
    configJson,
    localDirPath,
    installedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstalledPet &&
          other.id == this.id &&
          other.name == this.name &&
          other.isBuiltin == this.isBuiltin &&
          other.isCustom == this.isCustom &&
          other.configJson == this.configJson &&
          other.localDirPath == this.localDirPath &&
          other.installedAt == this.installedAt);
}

class InstalledPetsCompanion extends UpdateCompanion<InstalledPet> {
  final Value<String> id;
  final Value<String> name;
  final Value<bool> isBuiltin;
  final Value<bool> isCustom;
  final Value<String> configJson;
  final Value<String?> localDirPath;
  final Value<DateTime> installedAt;
  final Value<int> rowid;
  const InstalledPetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isBuiltin = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.configJson = const Value.absent(),
    this.localDirPath = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstalledPetsCompanion.insert({
    required String id,
    required String name,
    this.isBuiltin = const Value.absent(),
    this.isCustom = const Value.absent(),
    required String configJson,
    this.localDirPath = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       configJson = Value(configJson);
  static Insertable<InstalledPet> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? isBuiltin,
    Expression<bool>? isCustom,
    Expression<String>? configJson,
    Expression<String>? localDirPath,
    Expression<DateTime>? installedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isBuiltin != null) 'is_builtin': isBuiltin,
      if (isCustom != null) 'is_custom': isCustom,
      if (configJson != null) 'config_json': configJson,
      if (localDirPath != null) 'local_dir_path': localDirPath,
      if (installedAt != null) 'installed_at': installedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstalledPetsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<bool>? isBuiltin,
    Value<bool>? isCustom,
    Value<String>? configJson,
    Value<String?>? localDirPath,
    Value<DateTime>? installedAt,
    Value<int>? rowid,
  }) {
    return InstalledPetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isBuiltin: isBuiltin ?? this.isBuiltin,
      isCustom: isCustom ?? this.isCustom,
      configJson: configJson ?? this.configJson,
      localDirPath: localDirPath ?? this.localDirPath,
      installedAt: installedAt ?? this.installedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isBuiltin.present) {
      map['is_builtin'] = Variable<bool>(isBuiltin.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (localDirPath.present) {
      map['local_dir_path'] = Variable<String>(localDirPath.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<DateTime>(installedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstalledPetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isBuiltin: $isBuiltin, ')
          ..write('isCustom: $isCustom, ')
          ..write('configJson: $configJson, ')
          ..write('localDirPath: $localDirPath, ')
          ..write('installedAt: $installedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VoiceClipsTable extends VoiceClips
    with TableInfo<$VoiceClipsTable, VoiceClip> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VoiceClipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personaIdMeta = const VerificationMeta(
    'personaId',
  );
  @override
  late final GeneratedColumn<String> personaId = GeneratedColumn<String>(
    'persona_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('vi'),
  );
  static const VerificationMeta _triggerTagMeta = const VerificationMeta(
    'triggerTag',
  );
  @override
  late final GeneratedColumn<String> triggerTag = GeneratedColumn<String>(
    'trigger_tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toneVariantMeta = const VerificationMeta(
    'toneVariant',
  );
  @override
  late final GeneratedColumn<String> toneVariant = GeneratedColumn<String>(
    'tone_variant',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('default'),
  );
  static const VerificationMeta _transcriptMeta = const VerificationMeta(
    'transcript',
  );
  @override
  late final GeneratedColumn<String> transcript = GeneratedColumn<String>(
    'transcript',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localFilePathMeta = const VerificationMeta(
    'localFilePath',
  );
  @override
  late final GeneratedColumn<String> localFilePath = GeneratedColumn<String>(
    'local_file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastPlayedAtMeta = const VerificationMeta(
    'lastPlayedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastPlayedAt = GeneratedColumn<DateTime>(
    'last_played_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personaId,
    languageCode,
    triggerTag,
    toneVariant,
    transcript,
    localFilePath,
    durationMs,
    lastPlayedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'voice_clips';
  @override
  VerificationContext validateIntegrity(
    Insertable<VoiceClip> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('persona_id')) {
      context.handle(
        _personaIdMeta,
        personaId.isAcceptableOrUnknown(data['persona_id']!, _personaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personaIdMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    }
    if (data.containsKey('trigger_tag')) {
      context.handle(
        _triggerTagMeta,
        triggerTag.isAcceptableOrUnknown(data['trigger_tag']!, _triggerTagMeta),
      );
    } else if (isInserting) {
      context.missing(_triggerTagMeta);
    }
    if (data.containsKey('tone_variant')) {
      context.handle(
        _toneVariantMeta,
        toneVariant.isAcceptableOrUnknown(
          data['tone_variant']!,
          _toneVariantMeta,
        ),
      );
    }
    if (data.containsKey('transcript')) {
      context.handle(
        _transcriptMeta,
        transcript.isAcceptableOrUnknown(data['transcript']!, _transcriptMeta),
      );
    } else if (isInserting) {
      context.missing(_transcriptMeta);
    }
    if (data.containsKey('local_file_path')) {
      context.handle(
        _localFilePathMeta,
        localFilePath.isAcceptableOrUnknown(
          data['local_file_path']!,
          _localFilePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localFilePathMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('last_played_at')) {
      context.handle(
        _lastPlayedAtMeta,
        lastPlayedAt.isAcceptableOrUnknown(
          data['last_played_at']!,
          _lastPlayedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VoiceClip map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VoiceClip(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      personaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}persona_id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      triggerTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger_tag'],
      )!,
      toneVariant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tone_variant'],
      )!,
      transcript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript'],
      )!,
      localFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_file_path'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      lastPlayedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_played_at'],
      ),
    );
  }

  @override
  $VoiceClipsTable createAlias(String alias) {
    return $VoiceClipsTable(attachedDatabase, alias);
  }
}

class VoiceClip extends DataClass implements Insertable<VoiceClip> {
  final String id;
  final String personaId;
  final String languageCode;
  final String triggerTag;
  final String toneVariant;
  final String transcript;
  final String localFilePath;
  final int durationMs;
  final DateTime? lastPlayedAt;
  const VoiceClip({
    required this.id,
    required this.personaId,
    required this.languageCode,
    required this.triggerTag,
    required this.toneVariant,
    required this.transcript,
    required this.localFilePath,
    required this.durationMs,
    this.lastPlayedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['persona_id'] = Variable<String>(personaId);
    map['language_code'] = Variable<String>(languageCode);
    map['trigger_tag'] = Variable<String>(triggerTag);
    map['tone_variant'] = Variable<String>(toneVariant);
    map['transcript'] = Variable<String>(transcript);
    map['local_file_path'] = Variable<String>(localFilePath);
    map['duration_ms'] = Variable<int>(durationMs);
    if (!nullToAbsent || lastPlayedAt != null) {
      map['last_played_at'] = Variable<DateTime>(lastPlayedAt);
    }
    return map;
  }

  VoiceClipsCompanion toCompanion(bool nullToAbsent) {
    return VoiceClipsCompanion(
      id: Value(id),
      personaId: Value(personaId),
      languageCode: Value(languageCode),
      triggerTag: Value(triggerTag),
      toneVariant: Value(toneVariant),
      transcript: Value(transcript),
      localFilePath: Value(localFilePath),
      durationMs: Value(durationMs),
      lastPlayedAt: lastPlayedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPlayedAt),
    );
  }

  factory VoiceClip.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VoiceClip(
      id: serializer.fromJson<String>(json['id']),
      personaId: serializer.fromJson<String>(json['personaId']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      triggerTag: serializer.fromJson<String>(json['triggerTag']),
      toneVariant: serializer.fromJson<String>(json['toneVariant']),
      transcript: serializer.fromJson<String>(json['transcript']),
      localFilePath: serializer.fromJson<String>(json['localFilePath']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      lastPlayedAt: serializer.fromJson<DateTime?>(json['lastPlayedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'personaId': serializer.toJson<String>(personaId),
      'languageCode': serializer.toJson<String>(languageCode),
      'triggerTag': serializer.toJson<String>(triggerTag),
      'toneVariant': serializer.toJson<String>(toneVariant),
      'transcript': serializer.toJson<String>(transcript),
      'localFilePath': serializer.toJson<String>(localFilePath),
      'durationMs': serializer.toJson<int>(durationMs),
      'lastPlayedAt': serializer.toJson<DateTime?>(lastPlayedAt),
    };
  }

  VoiceClip copyWith({
    String? id,
    String? personaId,
    String? languageCode,
    String? triggerTag,
    String? toneVariant,
    String? transcript,
    String? localFilePath,
    int? durationMs,
    Value<DateTime?> lastPlayedAt = const Value.absent(),
  }) => VoiceClip(
    id: id ?? this.id,
    personaId: personaId ?? this.personaId,
    languageCode: languageCode ?? this.languageCode,
    triggerTag: triggerTag ?? this.triggerTag,
    toneVariant: toneVariant ?? this.toneVariant,
    transcript: transcript ?? this.transcript,
    localFilePath: localFilePath ?? this.localFilePath,
    durationMs: durationMs ?? this.durationMs,
    lastPlayedAt: lastPlayedAt.present ? lastPlayedAt.value : this.lastPlayedAt,
  );
  VoiceClip copyWithCompanion(VoiceClipsCompanion data) {
    return VoiceClip(
      id: data.id.present ? data.id.value : this.id,
      personaId: data.personaId.present ? data.personaId.value : this.personaId,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      triggerTag: data.triggerTag.present
          ? data.triggerTag.value
          : this.triggerTag,
      toneVariant: data.toneVariant.present
          ? data.toneVariant.value
          : this.toneVariant,
      transcript: data.transcript.present
          ? data.transcript.value
          : this.transcript,
      localFilePath: data.localFilePath.present
          ? data.localFilePath.value
          : this.localFilePath,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      lastPlayedAt: data.lastPlayedAt.present
          ? data.lastPlayedAt.value
          : this.lastPlayedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VoiceClip(')
          ..write('id: $id, ')
          ..write('personaId: $personaId, ')
          ..write('languageCode: $languageCode, ')
          ..write('triggerTag: $triggerTag, ')
          ..write('toneVariant: $toneVariant, ')
          ..write('transcript: $transcript, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('durationMs: $durationMs, ')
          ..write('lastPlayedAt: $lastPlayedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    personaId,
    languageCode,
    triggerTag,
    toneVariant,
    transcript,
    localFilePath,
    durationMs,
    lastPlayedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VoiceClip &&
          other.id == this.id &&
          other.personaId == this.personaId &&
          other.languageCode == this.languageCode &&
          other.triggerTag == this.triggerTag &&
          other.toneVariant == this.toneVariant &&
          other.transcript == this.transcript &&
          other.localFilePath == this.localFilePath &&
          other.durationMs == this.durationMs &&
          other.lastPlayedAt == this.lastPlayedAt);
}

class VoiceClipsCompanion extends UpdateCompanion<VoiceClip> {
  final Value<String> id;
  final Value<String> personaId;
  final Value<String> languageCode;
  final Value<String> triggerTag;
  final Value<String> toneVariant;
  final Value<String> transcript;
  final Value<String> localFilePath;
  final Value<int> durationMs;
  final Value<DateTime?> lastPlayedAt;
  final Value<int> rowid;
  const VoiceClipsCompanion({
    this.id = const Value.absent(),
    this.personaId = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.triggerTag = const Value.absent(),
    this.toneVariant = const Value.absent(),
    this.transcript = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.lastPlayedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VoiceClipsCompanion.insert({
    required String id,
    required String personaId,
    this.languageCode = const Value.absent(),
    required String triggerTag,
    this.toneVariant = const Value.absent(),
    required String transcript,
    required String localFilePath,
    this.durationMs = const Value.absent(),
    this.lastPlayedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       personaId = Value(personaId),
       triggerTag = Value(triggerTag),
       transcript = Value(transcript),
       localFilePath = Value(localFilePath);
  static Insertable<VoiceClip> custom({
    Expression<String>? id,
    Expression<String>? personaId,
    Expression<String>? languageCode,
    Expression<String>? triggerTag,
    Expression<String>? toneVariant,
    Expression<String>? transcript,
    Expression<String>? localFilePath,
    Expression<int>? durationMs,
    Expression<DateTime>? lastPlayedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personaId != null) 'persona_id': personaId,
      if (languageCode != null) 'language_code': languageCode,
      if (triggerTag != null) 'trigger_tag': triggerTag,
      if (toneVariant != null) 'tone_variant': toneVariant,
      if (transcript != null) 'transcript': transcript,
      if (localFilePath != null) 'local_file_path': localFilePath,
      if (durationMs != null) 'duration_ms': durationMs,
      if (lastPlayedAt != null) 'last_played_at': lastPlayedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VoiceClipsCompanion copyWith({
    Value<String>? id,
    Value<String>? personaId,
    Value<String>? languageCode,
    Value<String>? triggerTag,
    Value<String>? toneVariant,
    Value<String>? transcript,
    Value<String>? localFilePath,
    Value<int>? durationMs,
    Value<DateTime?>? lastPlayedAt,
    Value<int>? rowid,
  }) {
    return VoiceClipsCompanion(
      id: id ?? this.id,
      personaId: personaId ?? this.personaId,
      languageCode: languageCode ?? this.languageCode,
      triggerTag: triggerTag ?? this.triggerTag,
      toneVariant: toneVariant ?? this.toneVariant,
      transcript: transcript ?? this.transcript,
      localFilePath: localFilePath ?? this.localFilePath,
      durationMs: durationMs ?? this.durationMs,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (personaId.present) {
      map['persona_id'] = Variable<String>(personaId.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (triggerTag.present) {
      map['trigger_tag'] = Variable<String>(triggerTag.value);
    }
    if (toneVariant.present) {
      map['tone_variant'] = Variable<String>(toneVariant.value);
    }
    if (transcript.present) {
      map['transcript'] = Variable<String>(transcript.value);
    }
    if (localFilePath.present) {
      map['local_file_path'] = Variable<String>(localFilePath.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (lastPlayedAt.present) {
      map['last_played_at'] = Variable<DateTime>(lastPlayedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VoiceClipsCompanion(')
          ..write('id: $id, ')
          ..write('personaId: $personaId, ')
          ..write('languageCode: $languageCode, ')
          ..write('triggerTag: $triggerTag, ')
          ..write('toneVariant: $toneVariant, ')
          ..write('transcript: $transcript, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('durationMs: $durationMs, ')
          ..write('lastPlayedAt: $lastPlayedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatMessagesTable extends ChatMessages
    with TableInfo<$ChatMessagesTable, ChatMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personaIdMeta = const VerificationMeta(
    'personaId',
  );
  @override
  late final GeneratedColumn<String> personaId = GeneratedColumn<String>(
    'persona_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moodTagMeta = const VerificationMeta(
    'moodTag',
  );
  @override
  late final GeneratedColumn<String> moodTag = GeneratedColumn<String>(
    'mood_tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('general'),
  );
  static const VerificationMeta _suggestedActionTypeMeta =
      const VerificationMeta('suggestedActionType');
  @override
  late final GeneratedColumn<String> suggestedActionType =
      GeneratedColumn<String>(
        'suggested_action_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _suggestedActionLabelMeta =
      const VerificationMeta('suggestedActionLabel');
  @override
  late final GeneratedColumn<String> suggestedActionLabel =
      GeneratedColumn<String>(
        'suggested_action_label',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    personaId,
    sender,
    content,
    moodTag,
    suggestedActionType,
    suggestedActionLabel,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatMessage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('persona_id')) {
      context.handle(
        _personaIdMeta,
        personaId.isAcceptableOrUnknown(data['persona_id']!, _personaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personaIdMeta);
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('mood_tag')) {
      context.handle(
        _moodTagMeta,
        moodTag.isAcceptableOrUnknown(data['mood_tag']!, _moodTagMeta),
      );
    }
    if (data.containsKey('suggested_action_type')) {
      context.handle(
        _suggestedActionTypeMeta,
        suggestedActionType.isAcceptableOrUnknown(
          data['suggested_action_type']!,
          _suggestedActionTypeMeta,
        ),
      );
    }
    if (data.containsKey('suggested_action_label')) {
      context.handle(
        _suggestedActionLabelMeta,
        suggestedActionLabel.isAcceptableOrUnknown(
          data['suggested_action_label']!,
          _suggestedActionLabelMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatMessage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      personaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}persona_id'],
      )!,
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      moodTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood_tag'],
      )!,
      suggestedActionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggested_action_type'],
      ),
      suggestedActionLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggested_action_label'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ChatMessagesTable createAlias(String alias) {
    return $ChatMessagesTable(attachedDatabase, alias);
  }
}

class ChatMessage extends DataClass implements Insertable<ChatMessage> {
  final int id;
  final String petId;
  final String personaId;
  final String sender;
  final String content;
  final String moodTag;
  final String? suggestedActionType;
  final String? suggestedActionLabel;
  final DateTime createdAt;
  const ChatMessage({
    required this.id,
    required this.petId,
    required this.personaId,
    required this.sender,
    required this.content,
    required this.moodTag,
    this.suggestedActionType,
    this.suggestedActionLabel,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<String>(petId);
    map['persona_id'] = Variable<String>(personaId);
    map['sender'] = Variable<String>(sender);
    map['content'] = Variable<String>(content);
    map['mood_tag'] = Variable<String>(moodTag);
    if (!nullToAbsent || suggestedActionType != null) {
      map['suggested_action_type'] = Variable<String>(suggestedActionType);
    }
    if (!nullToAbsent || suggestedActionLabel != null) {
      map['suggested_action_label'] = Variable<String>(suggestedActionLabel);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChatMessagesCompanion toCompanion(bool nullToAbsent) {
    return ChatMessagesCompanion(
      id: Value(id),
      petId: Value(petId),
      personaId: Value(personaId),
      sender: Value(sender),
      content: Value(content),
      moodTag: Value(moodTag),
      suggestedActionType: suggestedActionType == null && nullToAbsent
          ? const Value.absent()
          : Value(suggestedActionType),
      suggestedActionLabel: suggestedActionLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(suggestedActionLabel),
      createdAt: Value(createdAt),
    );
  }

  factory ChatMessage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatMessage(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      personaId: serializer.fromJson<String>(json['personaId']),
      sender: serializer.fromJson<String>(json['sender']),
      content: serializer.fromJson<String>(json['content']),
      moodTag: serializer.fromJson<String>(json['moodTag']),
      suggestedActionType: serializer.fromJson<String?>(
        json['suggestedActionType'],
      ),
      suggestedActionLabel: serializer.fromJson<String?>(
        json['suggestedActionLabel'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<String>(petId),
      'personaId': serializer.toJson<String>(personaId),
      'sender': serializer.toJson<String>(sender),
      'content': serializer.toJson<String>(content),
      'moodTag': serializer.toJson<String>(moodTag),
      'suggestedActionType': serializer.toJson<String?>(suggestedActionType),
      'suggestedActionLabel': serializer.toJson<String?>(suggestedActionLabel),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChatMessage copyWith({
    int? id,
    String? petId,
    String? personaId,
    String? sender,
    String? content,
    String? moodTag,
    Value<String?> suggestedActionType = const Value.absent(),
    Value<String?> suggestedActionLabel = const Value.absent(),
    DateTime? createdAt,
  }) => ChatMessage(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    personaId: personaId ?? this.personaId,
    sender: sender ?? this.sender,
    content: content ?? this.content,
    moodTag: moodTag ?? this.moodTag,
    suggestedActionType: suggestedActionType.present
        ? suggestedActionType.value
        : this.suggestedActionType,
    suggestedActionLabel: suggestedActionLabel.present
        ? suggestedActionLabel.value
        : this.suggestedActionLabel,
    createdAt: createdAt ?? this.createdAt,
  );
  ChatMessage copyWithCompanion(ChatMessagesCompanion data) {
    return ChatMessage(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      personaId: data.personaId.present ? data.personaId.value : this.personaId,
      sender: data.sender.present ? data.sender.value : this.sender,
      content: data.content.present ? data.content.value : this.content,
      moodTag: data.moodTag.present ? data.moodTag.value : this.moodTag,
      suggestedActionType: data.suggestedActionType.present
          ? data.suggestedActionType.value
          : this.suggestedActionType,
      suggestedActionLabel: data.suggestedActionLabel.present
          ? data.suggestedActionLabel.value
          : this.suggestedActionLabel,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessage(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('personaId: $personaId, ')
          ..write('sender: $sender, ')
          ..write('content: $content, ')
          ..write('moodTag: $moodTag, ')
          ..write('suggestedActionType: $suggestedActionType, ')
          ..write('suggestedActionLabel: $suggestedActionLabel, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    personaId,
    sender,
    content,
    moodTag,
    suggestedActionType,
    suggestedActionLabel,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatMessage &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.personaId == this.personaId &&
          other.sender == this.sender &&
          other.content == this.content &&
          other.moodTag == this.moodTag &&
          other.suggestedActionType == this.suggestedActionType &&
          other.suggestedActionLabel == this.suggestedActionLabel &&
          other.createdAt == this.createdAt);
}

class ChatMessagesCompanion extends UpdateCompanion<ChatMessage> {
  final Value<int> id;
  final Value<String> petId;
  final Value<String> personaId;
  final Value<String> sender;
  final Value<String> content;
  final Value<String> moodTag;
  final Value<String?> suggestedActionType;
  final Value<String?> suggestedActionLabel;
  final Value<DateTime> createdAt;
  const ChatMessagesCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.personaId = const Value.absent(),
    this.sender = const Value.absent(),
    this.content = const Value.absent(),
    this.moodTag = const Value.absent(),
    this.suggestedActionType = const Value.absent(),
    this.suggestedActionLabel = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ChatMessagesCompanion.insert({
    this.id = const Value.absent(),
    required String petId,
    required String personaId,
    required String sender,
    required String content,
    this.moodTag = const Value.absent(),
    this.suggestedActionType = const Value.absent(),
    this.suggestedActionLabel = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : petId = Value(petId),
       personaId = Value(personaId),
       sender = Value(sender),
       content = Value(content);
  static Insertable<ChatMessage> custom({
    Expression<int>? id,
    Expression<String>? petId,
    Expression<String>? personaId,
    Expression<String>? sender,
    Expression<String>? content,
    Expression<String>? moodTag,
    Expression<String>? suggestedActionType,
    Expression<String>? suggestedActionLabel,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (personaId != null) 'persona_id': personaId,
      if (sender != null) 'sender': sender,
      if (content != null) 'content': content,
      if (moodTag != null) 'mood_tag': moodTag,
      if (suggestedActionType != null)
        'suggested_action_type': suggestedActionType,
      if (suggestedActionLabel != null)
        'suggested_action_label': suggestedActionLabel,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ChatMessagesCompanion copyWith({
    Value<int>? id,
    Value<String>? petId,
    Value<String>? personaId,
    Value<String>? sender,
    Value<String>? content,
    Value<String>? moodTag,
    Value<String?>? suggestedActionType,
    Value<String?>? suggestedActionLabel,
    Value<DateTime>? createdAt,
  }) {
    return ChatMessagesCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      personaId: personaId ?? this.personaId,
      sender: sender ?? this.sender,
      content: content ?? this.content,
      moodTag: moodTag ?? this.moodTag,
      suggestedActionType: suggestedActionType ?? this.suggestedActionType,
      suggestedActionLabel: suggestedActionLabel ?? this.suggestedActionLabel,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (personaId.present) {
      map['persona_id'] = Variable<String>(personaId.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (moodTag.present) {
      map['mood_tag'] = Variable<String>(moodTag.value);
    }
    if (suggestedActionType.present) {
      map['suggested_action_type'] = Variable<String>(
        suggestedActionType.value,
      );
    }
    if (suggestedActionLabel.present) {
      map['suggested_action_label'] = Variable<String>(
        suggestedActionLabel.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessagesCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('personaId: $personaId, ')
          ..write('sender: $sender, ')
          ..write('content: $content, ')
          ..write('moodTag: $moodTag, ')
          ..write('suggestedActionType: $suggestedActionType, ')
          ..write('suggestedActionLabel: $suggestedActionLabel, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $DailyRoutineBlocksTable dailyRoutineBlocks =
      $DailyRoutineBlocksTable(this);
  late final $AlarmsTable alarms = $AlarmsTable(this);
  late final $TodosTable todos = $TodosTable(this);
  late final $MoodCheckinsTable moodCheckins = $MoodCheckinsTable(this);
  late final $PersonalBaselinesTable personalBaselines =
      $PersonalBaselinesTable(this);
  late final $BehavioralEventsTable behavioralEvents = $BehavioralEventsTable(
    this,
  );
  late final $CompanionInteractionsTable companionInteractions =
      $CompanionInteractionsTable(this);
  late final $InstalledThemesTable installedThemes = $InstalledThemesTable(
    this,
  );
  late final $InstalledPersonasTable installedPersonas =
      $InstalledPersonasTable(this);
  late final $InstalledPetsTable installedPets = $InstalledPetsTable(this);
  late final $VoiceClipsTable voiceClips = $VoiceClipsTable(this);
  late final $ChatMessagesTable chatMessages = $ChatMessagesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProfiles,
    dailyRoutineBlocks,
    alarms,
    todos,
    moodCheckins,
    personalBaselines,
    behavioralEvents,
    companionInteractions,
    installedThemes,
    installedPersonas,
    installedPets,
    voiceClips,
    chatMessages,
  ];
}

typedef $$UserProfilesTableCreateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<int> id,
      Value<String> nickname,
      Value<String> userPronoun,
      Value<String> companionPronoun,
      Value<String> userGender,
      Value<int> userAge,
      Value<bool> useCustomPronouns,
      Value<String> chronotype,
      Value<bool> onboardingCompleted,
      Value<String> outputMode,
      Value<bool> autoTextOnSilent,
      Value<String> activeThemeId,
      Value<String> activePersonaId,
      Value<String> activePetId,
      Value<String> petCustomizationsJson,
      Value<bool> overlayEnabled,
      Value<double> overlaySize,
      Value<double> overlayOpacity,
      Value<String> overlayEdgeSide,
      Value<double> overlayYRatio,
      Value<bool> quietModeEnabled,
      Value<bool> signalAlarmEnabled,
      Value<bool> signalTodoEnabled,
      Value<bool> signalLateNightEnabled,
      Value<bool> signalMoodEnabled,
      Value<String> radioBgmId,
      Value<String?> customBgmPath,
      Value<double> radioBgmVolume,
      Value<DateTime> updatedAt,
    });
typedef $$UserProfilesTableUpdateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<int> id,
      Value<String> nickname,
      Value<String> userPronoun,
      Value<String> companionPronoun,
      Value<String> userGender,
      Value<int> userAge,
      Value<bool> useCustomPronouns,
      Value<String> chronotype,
      Value<bool> onboardingCompleted,
      Value<String> outputMode,
      Value<bool> autoTextOnSilent,
      Value<String> activeThemeId,
      Value<String> activePersonaId,
      Value<String> activePetId,
      Value<String> petCustomizationsJson,
      Value<bool> overlayEnabled,
      Value<double> overlaySize,
      Value<double> overlayOpacity,
      Value<String> overlayEdgeSide,
      Value<double> overlayYRatio,
      Value<bool> quietModeEnabled,
      Value<bool> signalAlarmEnabled,
      Value<bool> signalTodoEnabled,
      Value<bool> signalLateNightEnabled,
      Value<bool> signalMoodEnabled,
      Value<String> radioBgmId,
      Value<String?> customBgmPath,
      Value<double> radioBgmVolume,
      Value<DateTime> updatedAt,
    });

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userPronoun => $composableBuilder(
    column: $table.userPronoun,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get companionPronoun => $composableBuilder(
    column: $table.companionPronoun,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userGender => $composableBuilder(
    column: $table.userGender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userAge => $composableBuilder(
    column: $table.userAge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get useCustomPronouns => $composableBuilder(
    column: $table.useCustomPronouns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chronotype => $composableBuilder(
    column: $table.chronotype,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outputMode => $composableBuilder(
    column: $table.outputMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoTextOnSilent => $composableBuilder(
    column: $table.autoTextOnSilent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeThemeId => $composableBuilder(
    column: $table.activeThemeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activePersonaId => $composableBuilder(
    column: $table.activePersonaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activePetId => $composableBuilder(
    column: $table.activePetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get petCustomizationsJson => $composableBuilder(
    column: $table.petCustomizationsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get overlayEnabled => $composableBuilder(
    column: $table.overlayEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get overlaySize => $composableBuilder(
    column: $table.overlaySize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get overlayOpacity => $composableBuilder(
    column: $table.overlayOpacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overlayEdgeSide => $composableBuilder(
    column: $table.overlayEdgeSide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get overlayYRatio => $composableBuilder(
    column: $table.overlayYRatio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get quietModeEnabled => $composableBuilder(
    column: $table.quietModeEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get signalAlarmEnabled => $composableBuilder(
    column: $table.signalAlarmEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get signalTodoEnabled => $composableBuilder(
    column: $table.signalTodoEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get signalLateNightEnabled => $composableBuilder(
    column: $table.signalLateNightEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get signalMoodEnabled => $composableBuilder(
    column: $table.signalMoodEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get radioBgmId => $composableBuilder(
    column: $table.radioBgmId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customBgmPath => $composableBuilder(
    column: $table.customBgmPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get radioBgmVolume => $composableBuilder(
    column: $table.radioBgmVolume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userPronoun => $composableBuilder(
    column: $table.userPronoun,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get companionPronoun => $composableBuilder(
    column: $table.companionPronoun,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userGender => $composableBuilder(
    column: $table.userGender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userAge => $composableBuilder(
    column: $table.userAge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get useCustomPronouns => $composableBuilder(
    column: $table.useCustomPronouns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chronotype => $composableBuilder(
    column: $table.chronotype,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outputMode => $composableBuilder(
    column: $table.outputMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoTextOnSilent => $composableBuilder(
    column: $table.autoTextOnSilent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeThemeId => $composableBuilder(
    column: $table.activeThemeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activePersonaId => $composableBuilder(
    column: $table.activePersonaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activePetId => $composableBuilder(
    column: $table.activePetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get petCustomizationsJson => $composableBuilder(
    column: $table.petCustomizationsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get overlayEnabled => $composableBuilder(
    column: $table.overlayEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get overlaySize => $composableBuilder(
    column: $table.overlaySize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get overlayOpacity => $composableBuilder(
    column: $table.overlayOpacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overlayEdgeSide => $composableBuilder(
    column: $table.overlayEdgeSide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get overlayYRatio => $composableBuilder(
    column: $table.overlayYRatio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get quietModeEnabled => $composableBuilder(
    column: $table.quietModeEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get signalAlarmEnabled => $composableBuilder(
    column: $table.signalAlarmEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get signalTodoEnabled => $composableBuilder(
    column: $table.signalTodoEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get signalLateNightEnabled => $composableBuilder(
    column: $table.signalLateNightEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get signalMoodEnabled => $composableBuilder(
    column: $table.signalMoodEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get radioBgmId => $composableBuilder(
    column: $table.radioBgmId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customBgmPath => $composableBuilder(
    column: $table.customBgmPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get radioBgmVolume => $composableBuilder(
    column: $table.radioBgmVolume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get userPronoun => $composableBuilder(
    column: $table.userPronoun,
    builder: (column) => column,
  );

  GeneratedColumn<String> get companionPronoun => $composableBuilder(
    column: $table.companionPronoun,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userGender => $composableBuilder(
    column: $table.userGender,
    builder: (column) => column,
  );

  GeneratedColumn<int> get userAge =>
      $composableBuilder(column: $table.userAge, builder: (column) => column);

  GeneratedColumn<bool> get useCustomPronouns => $composableBuilder(
    column: $table.useCustomPronouns,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chronotype => $composableBuilder(
    column: $table.chronotype,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get outputMode => $composableBuilder(
    column: $table.outputMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoTextOnSilent => $composableBuilder(
    column: $table.autoTextOnSilent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeThemeId => $composableBuilder(
    column: $table.activeThemeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activePersonaId => $composableBuilder(
    column: $table.activePersonaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activePetId => $composableBuilder(
    column: $table.activePetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get petCustomizationsJson => $composableBuilder(
    column: $table.petCustomizationsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get overlayEnabled => $composableBuilder(
    column: $table.overlayEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<double> get overlaySize => $composableBuilder(
    column: $table.overlaySize,
    builder: (column) => column,
  );

  GeneratedColumn<double> get overlayOpacity => $composableBuilder(
    column: $table.overlayOpacity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get overlayEdgeSide => $composableBuilder(
    column: $table.overlayEdgeSide,
    builder: (column) => column,
  );

  GeneratedColumn<double> get overlayYRatio => $composableBuilder(
    column: $table.overlayYRatio,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get quietModeEnabled => $composableBuilder(
    column: $table.quietModeEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get signalAlarmEnabled => $composableBuilder(
    column: $table.signalAlarmEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get signalTodoEnabled => $composableBuilder(
    column: $table.signalTodoEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get signalLateNightEnabled => $composableBuilder(
    column: $table.signalLateNightEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get signalMoodEnabled => $composableBuilder(
    column: $table.signalMoodEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get radioBgmId => $composableBuilder(
    column: $table.radioBgmId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customBgmPath => $composableBuilder(
    column: $table.customBgmPath,
    builder: (column) => column,
  );

  GeneratedColumn<double> get radioBgmVolume => $composableBuilder(
    column: $table.radioBgmVolume,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfilesTable,
          UserProfile,
          $$UserProfilesTableFilterComposer,
          $$UserProfilesTableOrderingComposer,
          $$UserProfilesTableAnnotationComposer,
          $$UserProfilesTableCreateCompanionBuilder,
          $$UserProfilesTableUpdateCompanionBuilder,
          (
            UserProfile,
            BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>,
          ),
          UserProfile,
          PrefetchHooks Function()
        > {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<String> userPronoun = const Value.absent(),
                Value<String> companionPronoun = const Value.absent(),
                Value<String> userGender = const Value.absent(),
                Value<int> userAge = const Value.absent(),
                Value<bool> useCustomPronouns = const Value.absent(),
                Value<String> chronotype = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<String> outputMode = const Value.absent(),
                Value<bool> autoTextOnSilent = const Value.absent(),
                Value<String> activeThemeId = const Value.absent(),
                Value<String> activePersonaId = const Value.absent(),
                Value<String> activePetId = const Value.absent(),
                Value<String> petCustomizationsJson = const Value.absent(),
                Value<bool> overlayEnabled = const Value.absent(),
                Value<double> overlaySize = const Value.absent(),
                Value<double> overlayOpacity = const Value.absent(),
                Value<String> overlayEdgeSide = const Value.absent(),
                Value<double> overlayYRatio = const Value.absent(),
                Value<bool> quietModeEnabled = const Value.absent(),
                Value<bool> signalAlarmEnabled = const Value.absent(),
                Value<bool> signalTodoEnabled = const Value.absent(),
                Value<bool> signalLateNightEnabled = const Value.absent(),
                Value<bool> signalMoodEnabled = const Value.absent(),
                Value<String> radioBgmId = const Value.absent(),
                Value<String?> customBgmPath = const Value.absent(),
                Value<double> radioBgmVolume = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserProfilesCompanion(
                id: id,
                nickname: nickname,
                userPronoun: userPronoun,
                companionPronoun: companionPronoun,
                userGender: userGender,
                userAge: userAge,
                useCustomPronouns: useCustomPronouns,
                chronotype: chronotype,
                onboardingCompleted: onboardingCompleted,
                outputMode: outputMode,
                autoTextOnSilent: autoTextOnSilent,
                activeThemeId: activeThemeId,
                activePersonaId: activePersonaId,
                activePetId: activePetId,
                petCustomizationsJson: petCustomizationsJson,
                overlayEnabled: overlayEnabled,
                overlaySize: overlaySize,
                overlayOpacity: overlayOpacity,
                overlayEdgeSide: overlayEdgeSide,
                overlayYRatio: overlayYRatio,
                quietModeEnabled: quietModeEnabled,
                signalAlarmEnabled: signalAlarmEnabled,
                signalTodoEnabled: signalTodoEnabled,
                signalLateNightEnabled: signalLateNightEnabled,
                signalMoodEnabled: signalMoodEnabled,
                radioBgmId: radioBgmId,
                customBgmPath: customBgmPath,
                radioBgmVolume: radioBgmVolume,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<String> userPronoun = const Value.absent(),
                Value<String> companionPronoun = const Value.absent(),
                Value<String> userGender = const Value.absent(),
                Value<int> userAge = const Value.absent(),
                Value<bool> useCustomPronouns = const Value.absent(),
                Value<String> chronotype = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<String> outputMode = const Value.absent(),
                Value<bool> autoTextOnSilent = const Value.absent(),
                Value<String> activeThemeId = const Value.absent(),
                Value<String> activePersonaId = const Value.absent(),
                Value<String> activePetId = const Value.absent(),
                Value<String> petCustomizationsJson = const Value.absent(),
                Value<bool> overlayEnabled = const Value.absent(),
                Value<double> overlaySize = const Value.absent(),
                Value<double> overlayOpacity = const Value.absent(),
                Value<String> overlayEdgeSide = const Value.absent(),
                Value<double> overlayYRatio = const Value.absent(),
                Value<bool> quietModeEnabled = const Value.absent(),
                Value<bool> signalAlarmEnabled = const Value.absent(),
                Value<bool> signalTodoEnabled = const Value.absent(),
                Value<bool> signalLateNightEnabled = const Value.absent(),
                Value<bool> signalMoodEnabled = const Value.absent(),
                Value<String> radioBgmId = const Value.absent(),
                Value<String?> customBgmPath = const Value.absent(),
                Value<double> radioBgmVolume = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserProfilesCompanion.insert(
                id: id,
                nickname: nickname,
                userPronoun: userPronoun,
                companionPronoun: companionPronoun,
                userGender: userGender,
                userAge: userAge,
                useCustomPronouns: useCustomPronouns,
                chronotype: chronotype,
                onboardingCompleted: onboardingCompleted,
                outputMode: outputMode,
                autoTextOnSilent: autoTextOnSilent,
                activeThemeId: activeThemeId,
                activePersonaId: activePersonaId,
                activePetId: activePetId,
                petCustomizationsJson: petCustomizationsJson,
                overlayEnabled: overlayEnabled,
                overlaySize: overlaySize,
                overlayOpacity: overlayOpacity,
                overlayEdgeSide: overlayEdgeSide,
                overlayYRatio: overlayYRatio,
                quietModeEnabled: quietModeEnabled,
                signalAlarmEnabled: signalAlarmEnabled,
                signalTodoEnabled: signalTodoEnabled,
                signalLateNightEnabled: signalLateNightEnabled,
                signalMoodEnabled: signalMoodEnabled,
                radioBgmId: radioBgmId,
                customBgmPath: customBgmPath,
                radioBgmVolume: radioBgmVolume,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProfilesTable, UserProfile>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserProfilesTable,
                    UserProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfilesTable,
      UserProfile,
      $$UserProfilesTableFilterComposer,
      $$UserProfilesTableOrderingComposer,
      $$UserProfilesTableAnnotationComposer,
      $$UserProfilesTableCreateCompanionBuilder,
      $$UserProfilesTableUpdateCompanionBuilder,
      (
        UserProfile,
        BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>,
      ),
      UserProfile,
      PrefetchHooks Function()
    >;
typedef $$DailyRoutineBlocksTableCreateCompanionBuilder =
    DailyRoutineBlocksCompanion Function({
      Value<int> id,
      required String dayType,
      required String blockType,
      required String label,
      required int startMinute,
      required int endMinute,
      Value<bool> strictDnd,
      Value<bool> isEnabled,
    });
typedef $$DailyRoutineBlocksTableUpdateCompanionBuilder =
    DailyRoutineBlocksCompanion Function({
      Value<int> id,
      Value<String> dayType,
      Value<String> blockType,
      Value<String> label,
      Value<int> startMinute,
      Value<int> endMinute,
      Value<bool> strictDnd,
      Value<bool> isEnabled,
    });

class $$DailyRoutineBlocksTableFilterComposer
    extends Composer<_$AppDatabase, $DailyRoutineBlocksTable> {
  $$DailyRoutineBlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayType => $composableBuilder(
    column: $table.dayType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blockType => $composableBuilder(
    column: $table.blockType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get strictDnd => $composableBuilder(
    column: $table.strictDnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyRoutineBlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyRoutineBlocksTable> {
  $$DailyRoutineBlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayType => $composableBuilder(
    column: $table.dayType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blockType => $composableBuilder(
    column: $table.blockType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get strictDnd => $composableBuilder(
    column: $table.strictDnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyRoutineBlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyRoutineBlocksTable> {
  $$DailyRoutineBlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dayType =>
      $composableBuilder(column: $table.dayType, builder: (column) => column);

  GeneratedColumn<String> get blockType =>
      $composableBuilder(column: $table.blockType, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endMinute =>
      $composableBuilder(column: $table.endMinute, builder: (column) => column);

  GeneratedColumn<bool> get strictDnd =>
      $composableBuilder(column: $table.strictDnd, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);
}

class $$DailyRoutineBlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyRoutineBlocksTable,
          DailyRoutineBlock,
          $$DailyRoutineBlocksTableFilterComposer,
          $$DailyRoutineBlocksTableOrderingComposer,
          $$DailyRoutineBlocksTableAnnotationComposer,
          $$DailyRoutineBlocksTableCreateCompanionBuilder,
          $$DailyRoutineBlocksTableUpdateCompanionBuilder,
          (
            DailyRoutineBlock,
            BaseReferences<
              _$AppDatabase,
              $DailyRoutineBlocksTable,
              DailyRoutineBlock
            >,
          ),
          DailyRoutineBlock,
          PrefetchHooks Function()
        > {
  $$DailyRoutineBlocksTableTableManager(
    _$AppDatabase db,
    $DailyRoutineBlocksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyRoutineBlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyRoutineBlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyRoutineBlocksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> dayType = const Value.absent(),
                Value<String> blockType = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> startMinute = const Value.absent(),
                Value<int> endMinute = const Value.absent(),
                Value<bool> strictDnd = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
              }) => DailyRoutineBlocksCompanion(
                id: id,
                dayType: dayType,
                blockType: blockType,
                label: label,
                startMinute: startMinute,
                endMinute: endMinute,
                strictDnd: strictDnd,
                isEnabled: isEnabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String dayType,
                required String blockType,
                required String label,
                required int startMinute,
                required int endMinute,
                Value<bool> strictDnd = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
              }) => DailyRoutineBlocksCompanion.insert(
                id: id,
                dayType: dayType,
                blockType: blockType,
                label: label,
                startMinute: startMinute,
                endMinute: endMinute,
                strictDnd: strictDnd,
                isEnabled: isEnabled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyRoutineBlocksTable, DailyRoutineBlock>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyRoutineBlocksTable,
                    DailyRoutineBlock
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyRoutineBlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyRoutineBlocksTable,
      DailyRoutineBlock,
      $$DailyRoutineBlocksTableFilterComposer,
      $$DailyRoutineBlocksTableOrderingComposer,
      $$DailyRoutineBlocksTableAnnotationComposer,
      $$DailyRoutineBlocksTableCreateCompanionBuilder,
      $$DailyRoutineBlocksTableUpdateCompanionBuilder,
      (
        DailyRoutineBlock,
        BaseReferences<
          _$AppDatabase,
          $DailyRoutineBlocksTable,
          DailyRoutineBlock
        >,
      ),
      DailyRoutineBlock,
      PrefetchHooks Function()
    >;
typedef $$AlarmsTableCreateCompanionBuilder = AlarmsCompanion Function({
  Value<int> id,
  Value<String> label,
  required int hour,
  required int minute,
  Value<String> repeatDaysJson,
  Value<bool> isEnabled,
  Value<String> ringtoneAsset,
  Value<String?> personaId,
  Value<bool> readTodosAfter,
  Value<int> snoozeMinutes,
  Value<double> volume,
  Value<int> fadeInSeconds,
  Value<DateTime> createdAt,
});
typedef $$AlarmsTableUpdateCompanionBuilder = AlarmsCompanion Function({
  Value<int> id,
  Value<String> label,
  Value<int> hour,
  Value<int> minute,
  Value<String> repeatDaysJson,
  Value<bool> isEnabled,
  Value<String> ringtoneAsset,
  Value<String?> personaId,
  Value<bool> readTodosAfter,
  Value<int> snoozeMinutes,
  Value<double> volume,
  Value<int> fadeInSeconds,
  Value<DateTime> createdAt,
});

class $$AlarmsTableFilterComposer
    extends Composer<_$AppDatabase, $AlarmsTable> {
  $$AlarmsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatDaysJson => $composableBuilder(
    column: $table.repeatDaysJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ringtoneAsset => $composableBuilder(
    column: $table.ringtoneAsset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personaId => $composableBuilder(
    column: $table.personaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get readTodosAfter => $composableBuilder(
    column: $table.readTodosAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozeMinutes => $composableBuilder(
    column: $table.snoozeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fadeInSeconds => $composableBuilder(
    column: $table.fadeInSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlarmsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlarmsTable> {
  $$AlarmsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatDaysJson => $composableBuilder(
    column: $table.repeatDaysJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ringtoneAsset => $composableBuilder(
    column: $table.ringtoneAsset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personaId => $composableBuilder(
    column: $table.personaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get readTodosAfter => $composableBuilder(
    column: $table.readTodosAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozeMinutes => $composableBuilder(
    column: $table.snoozeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fadeInSeconds => $composableBuilder(
    column: $table.fadeInSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlarmsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlarmsTable> {
  $$AlarmsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<String> get repeatDaysJson => $composableBuilder(
    column: $table.repeatDaysJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<String> get ringtoneAsset => $composableBuilder(
    column: $table.ringtoneAsset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get personaId =>
      $composableBuilder(column: $table.personaId, builder: (column) => column);

  GeneratedColumn<bool> get readTodosAfter => $composableBuilder(
    column: $table.readTodosAfter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snoozeMinutes => $composableBuilder(
    column: $table.snoozeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get volume =>
      $composableBuilder(column: $table.volume, builder: (column) => column);

  GeneratedColumn<int> get fadeInSeconds => $composableBuilder(
    column: $table.fadeInSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AlarmsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlarmsTable,
          Alarm,
          $$AlarmsTableFilterComposer,
          $$AlarmsTableOrderingComposer,
          $$AlarmsTableAnnotationComposer,
          $$AlarmsTableCreateCompanionBuilder,
          $$AlarmsTableUpdateCompanionBuilder,
          (Alarm, BaseReferences<_$AppDatabase, $AlarmsTable, Alarm>),
          Alarm,
          PrefetchHooks Function()
        > {
  $$AlarmsTableTableManager(_$AppDatabase db, $AlarmsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlarmsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlarmsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlarmsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> minute = const Value.absent(),
                Value<String> repeatDaysJson = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<String> ringtoneAsset = const Value.absent(),
                Value<String?> personaId = const Value.absent(),
                Value<bool> readTodosAfter = const Value.absent(),
                Value<int> snoozeMinutes = const Value.absent(),
                Value<double> volume = const Value.absent(),
                Value<int> fadeInSeconds = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AlarmsCompanion(
                id: id,
                label: label,
                hour: hour,
                minute: minute,
                repeatDaysJson: repeatDaysJson,
                isEnabled: isEnabled,
                ringtoneAsset: ringtoneAsset,
                personaId: personaId,
                readTodosAfter: readTodosAfter,
                snoozeMinutes: snoozeMinutes,
                volume: volume,
                fadeInSeconds: fadeInSeconds,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                required int hour,
                required int minute,
                Value<String> repeatDaysJson = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<String> ringtoneAsset = const Value.absent(),
                Value<String?> personaId = const Value.absent(),
                Value<bool> readTodosAfter = const Value.absent(),
                Value<int> snoozeMinutes = const Value.absent(),
                Value<double> volume = const Value.absent(),
                Value<int> fadeInSeconds = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AlarmsCompanion.insert(
                id: id,
                label: label,
                hour: hour,
                minute: minute,
                repeatDaysJson: repeatDaysJson,
                isEnabled: isEnabled,
                ringtoneAsset: ringtoneAsset,
                personaId: personaId,
                readTodosAfter: readTodosAfter,
                snoozeMinutes: snoozeMinutes,
                volume: volume,
                fadeInSeconds: fadeInSeconds,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlarmsTable, Alarm>(table),
                  BaseReferences<_$AppDatabase, $AlarmsTable, Alarm>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlarmsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlarmsTable,
      Alarm,
      $$AlarmsTableFilterComposer,
      $$AlarmsTableOrderingComposer,
      $$AlarmsTableAnnotationComposer,
      $$AlarmsTableCreateCompanionBuilder,
      $$AlarmsTableUpdateCompanionBuilder,
      (Alarm, BaseReferences<_$AppDatabase, $AlarmsTable, Alarm>),
      Alarm,
      PrefetchHooks Function()
    >;
typedef $$TodosTableCreateCompanionBuilder = TodosCompanion Function({
  Value<int> id,
  required String title,
  Value<String?> note,
  Value<DateTime?> dueDate,
  Value<DateTime?> reminderTime,
  Value<int> priority,
  Value<String> effortTag,
  Value<bool> isCompleted,
  Value<int> rescheduleCount,
  Value<DateTime?> completedAt,
  Value<DateTime> createdAt,
});
typedef $$TodosTableUpdateCompanionBuilder = TodosCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String?> note,
  Value<DateTime?> dueDate,
  Value<DateTime?> reminderTime,
  Value<int> priority,
  Value<String> effortTag,
  Value<bool> isCompleted,
  Value<int> rescheduleCount,
  Value<DateTime?> completedAt,
  Value<DateTime> createdAt,
});

class $$TodosTableFilterComposer extends Composer<_$AppDatabase, $TodosTable> {
  $$TodosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effortTag => $composableBuilder(
    column: $table.effortTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rescheduleCount => $composableBuilder(
    column: $table.rescheduleCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TodosTableOrderingComposer
    extends Composer<_$AppDatabase, $TodosTable> {
  $$TodosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effortTag => $composableBuilder(
    column: $table.effortTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rescheduleCount => $composableBuilder(
    column: $table.rescheduleCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TodosTableAnnotationComposer
    extends Composer<_$AppDatabase, $TodosTable> {
  $$TodosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<DateTime> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get effortTag =>
      $composableBuilder(column: $table.effortTag, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rescheduleCount => $composableBuilder(
    column: $table.rescheduleCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TodosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TodosTable,
          Todo,
          $$TodosTableFilterComposer,
          $$TodosTableOrderingComposer,
          $$TodosTableAnnotationComposer,
          $$TodosTableCreateCompanionBuilder,
          $$TodosTableUpdateCompanionBuilder,
          (Todo, BaseReferences<_$AppDatabase, $TodosTable, Todo>),
          Todo,
          PrefetchHooks Function()
        > {
  $$TodosTableTableManager(_$AppDatabase db, $TodosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TodosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TodosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TodosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<DateTime?> reminderTime = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<String> effortTag = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<int> rescheduleCount = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TodosCompanion(
                id: id,
                title: title,
                note: note,
                dueDate: dueDate,
                reminderTime: reminderTime,
                priority: priority,
                effortTag: effortTag,
                isCompleted: isCompleted,
                rescheduleCount: rescheduleCount,
                completedAt: completedAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String?> note = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<DateTime?> reminderTime = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<String> effortTag = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<int> rescheduleCount = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TodosCompanion.insert(
                id: id,
                title: title,
                note: note,
                dueDate: dueDate,
                reminderTime: reminderTime,
                priority: priority,
                effortTag: effortTag,
                isCompleted: isCompleted,
                rescheduleCount: rescheduleCount,
                completedAt: completedAt,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TodosTable, Todo>(table),
                  BaseReferences<_$AppDatabase, $TodosTable, Todo>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TodosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TodosTable,
      Todo,
      $$TodosTableFilterComposer,
      $$TodosTableOrderingComposer,
      $$TodosTableAnnotationComposer,
      $$TodosTableCreateCompanionBuilder,
      $$TodosTableUpdateCompanionBuilder,
      (Todo, BaseReferences<_$AppDatabase, $TodosTable, Todo>),
      Todo,
      PrefetchHooks Function()
    >;
typedef $$MoodCheckinsTableCreateCompanionBuilder =
    MoodCheckinsCompanion Function({
      Value<int> id,
      required String moodCode,
      Value<String?> note,
      Value<DateTime> createdAt,
    });
typedef $$MoodCheckinsTableUpdateCompanionBuilder =
    MoodCheckinsCompanion Function({
      Value<int> id,
      Value<String> moodCode,
      Value<String?> note,
      Value<DateTime> createdAt,
    });

class $$MoodCheckinsTableFilterComposer
    extends Composer<_$AppDatabase, $MoodCheckinsTable> {
  $$MoodCheckinsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moodCode => $composableBuilder(
    column: $table.moodCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MoodCheckinsTableOrderingComposer
    extends Composer<_$AppDatabase, $MoodCheckinsTable> {
  $$MoodCheckinsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moodCode => $composableBuilder(
    column: $table.moodCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MoodCheckinsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MoodCheckinsTable> {
  $$MoodCheckinsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get moodCode =>
      $composableBuilder(column: $table.moodCode, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MoodCheckinsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MoodCheckinsTable,
          MoodCheckin,
          $$MoodCheckinsTableFilterComposer,
          $$MoodCheckinsTableOrderingComposer,
          $$MoodCheckinsTableAnnotationComposer,
          $$MoodCheckinsTableCreateCompanionBuilder,
          $$MoodCheckinsTableUpdateCompanionBuilder,
          (
            MoodCheckin,
            BaseReferences<_$AppDatabase, $MoodCheckinsTable, MoodCheckin>,
          ),
          MoodCheckin,
          PrefetchHooks Function()
        > {
  $$MoodCheckinsTableTableManager(_$AppDatabase db, $MoodCheckinsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoodCheckinsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoodCheckinsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MoodCheckinsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> moodCode = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MoodCheckinsCompanion(
                id: id,
                moodCode: moodCode,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String moodCode,
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MoodCheckinsCompanion.insert(
                id: id,
                moodCode: moodCode,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MoodCheckinsTable, MoodCheckin>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MoodCheckinsTable,
                    MoodCheckin
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MoodCheckinsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MoodCheckinsTable,
      MoodCheckin,
      $$MoodCheckinsTableFilterComposer,
      $$MoodCheckinsTableOrderingComposer,
      $$MoodCheckinsTableAnnotationComposer,
      $$MoodCheckinsTableCreateCompanionBuilder,
      $$MoodCheckinsTableUpdateCompanionBuilder,
      (
        MoodCheckin,
        BaseReferences<_$AppDatabase, $MoodCheckinsTable, MoodCheckin>,
      ),
      MoodCheckin,
      PrefetchHooks Function()
    >;
typedef $$PersonalBaselinesTableCreateCompanionBuilder =
    PersonalBaselinesCompanion Function({
      required String metricKey,
      required double emaValue,
      Value<int> sampleCount,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$PersonalBaselinesTableUpdateCompanionBuilder =
    PersonalBaselinesCompanion Function({
      Value<String> metricKey,
      Value<double> emaValue,
      Value<int> sampleCount,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PersonalBaselinesTableFilterComposer
    extends Composer<_$AppDatabase, $PersonalBaselinesTable> {
  $$PersonalBaselinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get metricKey => $composableBuilder(
    column: $table.metricKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get emaValue => $composableBuilder(
    column: $table.emaValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonalBaselinesTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonalBaselinesTable> {
  $$PersonalBaselinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get metricKey => $composableBuilder(
    column: $table.metricKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get emaValue => $composableBuilder(
    column: $table.emaValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonalBaselinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonalBaselinesTable> {
  $$PersonalBaselinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get metricKey =>
      $composableBuilder(column: $table.metricKey, builder: (column) => column);

  GeneratedColumn<double> get emaValue =>
      $composableBuilder(column: $table.emaValue, builder: (column) => column);

  GeneratedColumn<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PersonalBaselinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonalBaselinesTable,
          PersonalBaseline,
          $$PersonalBaselinesTableFilterComposer,
          $$PersonalBaselinesTableOrderingComposer,
          $$PersonalBaselinesTableAnnotationComposer,
          $$PersonalBaselinesTableCreateCompanionBuilder,
          $$PersonalBaselinesTableUpdateCompanionBuilder,
          (
            PersonalBaseline,
            BaseReferences<
              _$AppDatabase,
              $PersonalBaselinesTable,
              PersonalBaseline
            >,
          ),
          PersonalBaseline,
          PrefetchHooks Function()
        > {
  $$PersonalBaselinesTableTableManager(
    _$AppDatabase db,
    $PersonalBaselinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonalBaselinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonalBaselinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonalBaselinesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> metricKey = const Value.absent(),
                Value<double> emaValue = const Value.absent(),
                Value<int> sampleCount = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonalBaselinesCompanion(
                metricKey: metricKey,
                emaValue: emaValue,
                sampleCount: sampleCount,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String metricKey,
                required double emaValue,
                Value<int> sampleCount = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonalBaselinesCompanion.insert(
                metricKey: metricKey,
                emaValue: emaValue,
                sampleCount: sampleCount,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonalBaselinesTable, PersonalBaseline>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PersonalBaselinesTable,
                    PersonalBaseline
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonalBaselinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonalBaselinesTable,
      PersonalBaseline,
      $$PersonalBaselinesTableFilterComposer,
      $$PersonalBaselinesTableOrderingComposer,
      $$PersonalBaselinesTableAnnotationComposer,
      $$PersonalBaselinesTableCreateCompanionBuilder,
      $$PersonalBaselinesTableUpdateCompanionBuilder,
      (
        PersonalBaseline,
        BaseReferences<
          _$AppDatabase,
          $PersonalBaselinesTable,
          PersonalBaseline
        >,
      ),
      PersonalBaseline,
      PrefetchHooks Function()
    >;
typedef $$BehavioralEventsTableCreateCompanionBuilder =
    BehavioralEventsCompanion Function({
      Value<int> id,
      required String eventType,
      Value<int> scoreDelta,
      Value<String?> contextJson,
      Value<DateTime> createdAt,
    });
typedef $$BehavioralEventsTableUpdateCompanionBuilder =
    BehavioralEventsCompanion Function({
      Value<int> id,
      Value<String> eventType,
      Value<int> scoreDelta,
      Value<String?> contextJson,
      Value<DateTime> createdAt,
    });

class $$BehavioralEventsTableFilterComposer
    extends Composer<_$AppDatabase, $BehavioralEventsTable> {
  $$BehavioralEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scoreDelta => $composableBuilder(
    column: $table.scoreDelta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contextJson => $composableBuilder(
    column: $table.contextJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BehavioralEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $BehavioralEventsTable> {
  $$BehavioralEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scoreDelta => $composableBuilder(
    column: $table.scoreDelta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contextJson => $composableBuilder(
    column: $table.contextJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BehavioralEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BehavioralEventsTable> {
  $$BehavioralEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<int> get scoreDelta => $composableBuilder(
    column: $table.scoreDelta,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contextJson => $composableBuilder(
    column: $table.contextJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BehavioralEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BehavioralEventsTable,
          BehavioralEvent,
          $$BehavioralEventsTableFilterComposer,
          $$BehavioralEventsTableOrderingComposer,
          $$BehavioralEventsTableAnnotationComposer,
          $$BehavioralEventsTableCreateCompanionBuilder,
          $$BehavioralEventsTableUpdateCompanionBuilder,
          (
            BehavioralEvent,
            BaseReferences<
              _$AppDatabase,
              $BehavioralEventsTable,
              BehavioralEvent
            >,
          ),
          BehavioralEvent,
          PrefetchHooks Function()
        > {
  $$BehavioralEventsTableTableManager(
    _$AppDatabase db,
    $BehavioralEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BehavioralEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BehavioralEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BehavioralEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<int> scoreDelta = const Value.absent(),
                Value<String?> contextJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BehavioralEventsCompanion(
                id: id,
                eventType: eventType,
                scoreDelta: scoreDelta,
                contextJson: contextJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String eventType,
                Value<int> scoreDelta = const Value.absent(),
                Value<String?> contextJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BehavioralEventsCompanion.insert(
                id: id,
                eventType: eventType,
                scoreDelta: scoreDelta,
                contextJson: contextJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BehavioralEventsTable, BehavioralEvent>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BehavioralEventsTable,
                    BehavioralEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BehavioralEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BehavioralEventsTable,
      BehavioralEvent,
      $$BehavioralEventsTableFilterComposer,
      $$BehavioralEventsTableOrderingComposer,
      $$BehavioralEventsTableAnnotationComposer,
      $$BehavioralEventsTableCreateCompanionBuilder,
      $$BehavioralEventsTableUpdateCompanionBuilder,
      (
        BehavioralEvent,
        BaseReferences<_$AppDatabase, $BehavioralEventsTable, BehavioralEvent>,
      ),
      BehavioralEvent,
      PrefetchHooks Function()
    >;
typedef $$CompanionInteractionsTableCreateCompanionBuilder =
    CompanionInteractionsCompanion Function({
      Value<int> id,
      required String personaId,
      required String triggerReason,
      required String messageKey,
      required String deliveryMode,
      required int hourBucket,
      Value<int> fatigueScore,
      Value<String> feedback,
      Value<String> explanation,
      Value<DateTime> shownAt,
    });
typedef $$CompanionInteractionsTableUpdateCompanionBuilder =
    CompanionInteractionsCompanion Function({
      Value<int> id,
      Value<String> personaId,
      Value<String> triggerReason,
      Value<String> messageKey,
      Value<String> deliveryMode,
      Value<int> hourBucket,
      Value<int> fatigueScore,
      Value<String> feedback,
      Value<String> explanation,
      Value<DateTime> shownAt,
    });

class $$CompanionInteractionsTableFilterComposer
    extends Composer<_$AppDatabase, $CompanionInteractionsTable> {
  $$CompanionInteractionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personaId => $composableBuilder(
    column: $table.personaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggerReason => $composableBuilder(
    column: $table.triggerReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageKey => $composableBuilder(
    column: $table.messageKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryMode => $composableBuilder(
    column: $table.deliveryMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hourBucket => $composableBuilder(
    column: $table.hourBucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fatigueScore => $composableBuilder(
    column: $table.fatigueScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feedback => $composableBuilder(
    column: $table.feedback,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get shownAt => $composableBuilder(
    column: $table.shownAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CompanionInteractionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CompanionInteractionsTable> {
  $$CompanionInteractionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personaId => $composableBuilder(
    column: $table.personaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggerReason => $composableBuilder(
    column: $table.triggerReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageKey => $composableBuilder(
    column: $table.messageKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryMode => $composableBuilder(
    column: $table.deliveryMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hourBucket => $composableBuilder(
    column: $table.hourBucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fatigueScore => $composableBuilder(
    column: $table.fatigueScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feedback => $composableBuilder(
    column: $table.feedback,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get shownAt => $composableBuilder(
    column: $table.shownAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CompanionInteractionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompanionInteractionsTable> {
  $$CompanionInteractionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get personaId =>
      $composableBuilder(column: $table.personaId, builder: (column) => column);

  GeneratedColumn<String> get triggerReason => $composableBuilder(
    column: $table.triggerReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get messageKey => $composableBuilder(
    column: $table.messageKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deliveryMode => $composableBuilder(
    column: $table.deliveryMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hourBucket => $composableBuilder(
    column: $table.hourBucket,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fatigueScore => $composableBuilder(
    column: $table.fatigueScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get feedback =>
      $composableBuilder(column: $table.feedback, builder: (column) => column);

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get shownAt =>
      $composableBuilder(column: $table.shownAt, builder: (column) => column);
}

class $$CompanionInteractionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompanionInteractionsTable,
          CompanionInteraction,
          $$CompanionInteractionsTableFilterComposer,
          $$CompanionInteractionsTableOrderingComposer,
          $$CompanionInteractionsTableAnnotationComposer,
          $$CompanionInteractionsTableCreateCompanionBuilder,
          $$CompanionInteractionsTableUpdateCompanionBuilder,
          (
            CompanionInteraction,
            BaseReferences<
              _$AppDatabase,
              $CompanionInteractionsTable,
              CompanionInteraction
            >,
          ),
          CompanionInteraction,
          PrefetchHooks Function()
        > {
  $$CompanionInteractionsTableTableManager(
    _$AppDatabase db,
    $CompanionInteractionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompanionInteractionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CompanionInteractionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CompanionInteractionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> personaId = const Value.absent(),
                Value<String> triggerReason = const Value.absent(),
                Value<String> messageKey = const Value.absent(),
                Value<String> deliveryMode = const Value.absent(),
                Value<int> hourBucket = const Value.absent(),
                Value<int> fatigueScore = const Value.absent(),
                Value<String> feedback = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<DateTime> shownAt = const Value.absent(),
              }) => CompanionInteractionsCompanion(
                id: id,
                personaId: personaId,
                triggerReason: triggerReason,
                messageKey: messageKey,
                deliveryMode: deliveryMode,
                hourBucket: hourBucket,
                fatigueScore: fatigueScore,
                feedback: feedback,
                explanation: explanation,
                shownAt: shownAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String personaId,
                required String triggerReason,
                required String messageKey,
                required String deliveryMode,
                required int hourBucket,
                Value<int> fatigueScore = const Value.absent(),
                Value<String> feedback = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<DateTime> shownAt = const Value.absent(),
              }) => CompanionInteractionsCompanion.insert(
                id: id,
                personaId: personaId,
                triggerReason: triggerReason,
                messageKey: messageKey,
                deliveryMode: deliveryMode,
                hourBucket: hourBucket,
                fatigueScore: fatigueScore,
                feedback: feedback,
                explanation: explanation,
                shownAt: shownAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CompanionInteractionsTable,
                    CompanionInteraction
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CompanionInteractionsTable,
                    CompanionInteraction
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CompanionInteractionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompanionInteractionsTable,
      CompanionInteraction,
      $$CompanionInteractionsTableFilterComposer,
      $$CompanionInteractionsTableOrderingComposer,
      $$CompanionInteractionsTableAnnotationComposer,
      $$CompanionInteractionsTableCreateCompanionBuilder,
      $$CompanionInteractionsTableUpdateCompanionBuilder,
      (
        CompanionInteraction,
        BaseReferences<
          _$AppDatabase,
          $CompanionInteractionsTable,
          CompanionInteraction
        >,
      ),
      CompanionInteraction,
      PrefetchHooks Function()
    >;
typedef $$InstalledThemesTableCreateCompanionBuilder =
    InstalledThemesCompanion Function({
      required String id,
      required String name,
      Value<bool> isBuiltin,
      Value<bool> isCustom,
      required String configJson,
      Value<String?> localDirPath,
      Value<DateTime> installedAt,
      Value<int> rowid,
    });
typedef $$InstalledThemesTableUpdateCompanionBuilder =
    InstalledThemesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<bool> isBuiltin,
      Value<bool> isCustom,
      Value<String> configJson,
      Value<String?> localDirPath,
      Value<DateTime> installedAt,
      Value<int> rowid,
    });

class $$InstalledThemesTableFilterComposer
    extends Composer<_$AppDatabase, $InstalledThemesTable> {
  $$InstalledThemesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBuiltin => $composableBuilder(
    column: $table.isBuiltin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDirPath => $composableBuilder(
    column: $table.localDirPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InstalledThemesTableOrderingComposer
    extends Composer<_$AppDatabase, $InstalledThemesTable> {
  $$InstalledThemesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBuiltin => $composableBuilder(
    column: $table.isBuiltin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDirPath => $composableBuilder(
    column: $table.localDirPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InstalledThemesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstalledThemesTable> {
  $$InstalledThemesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isBuiltin =>
      $composableBuilder(column: $table.isBuiltin, builder: (column) => column);

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDirPath => $composableBuilder(
    column: $table.localDirPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );
}

class $$InstalledThemesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InstalledThemesTable,
          InstalledTheme,
          $$InstalledThemesTableFilterComposer,
          $$InstalledThemesTableOrderingComposer,
          $$InstalledThemesTableAnnotationComposer,
          $$InstalledThemesTableCreateCompanionBuilder,
          $$InstalledThemesTableUpdateCompanionBuilder,
          (
            InstalledTheme,
            BaseReferences<
              _$AppDatabase,
              $InstalledThemesTable,
              InstalledTheme
            >,
          ),
          InstalledTheme,
          PrefetchHooks Function()
        > {
  $$InstalledThemesTableTableManager(
    _$AppDatabase db,
    $InstalledThemesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstalledThemesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstalledThemesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstalledThemesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isBuiltin = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<String?> localDirPath = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledThemesCompanion(
                id: id,
                name: name,
                isBuiltin: isBuiltin,
                isCustom: isCustom,
                configJson: configJson,
                localDirPath: localDirPath,
                installedAt: installedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<bool> isBuiltin = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                required String configJson,
                Value<String?> localDirPath = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledThemesCompanion.insert(
                id: id,
                name: name,
                isBuiltin: isBuiltin,
                isCustom: isCustom,
                configJson: configJson,
                localDirPath: localDirPath,
                installedAt: installedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InstalledThemesTable, InstalledTheme>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $InstalledThemesTable,
                    InstalledTheme
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InstalledThemesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InstalledThemesTable,
      InstalledTheme,
      $$InstalledThemesTableFilterComposer,
      $$InstalledThemesTableOrderingComposer,
      $$InstalledThemesTableAnnotationComposer,
      $$InstalledThemesTableCreateCompanionBuilder,
      $$InstalledThemesTableUpdateCompanionBuilder,
      (
        InstalledTheme,
        BaseReferences<_$AppDatabase, $InstalledThemesTable, InstalledTheme>,
      ),
      InstalledTheme,
      PrefetchHooks Function()
    >;
typedef $$InstalledPersonasTableCreateCompanionBuilder =
    InstalledPersonasCompanion Function({
      required String id,
      required String name,
      required String roleType,
      required String voiceGender,
      Value<String> languageCode,
      Value<bool> isBuiltin,
      required String configJson,
      Value<String?> localDirPath,
      Value<DateTime> installedAt,
      Value<int> rowid,
    });
typedef $$InstalledPersonasTableUpdateCompanionBuilder =
    InstalledPersonasCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> roleType,
      Value<String> voiceGender,
      Value<String> languageCode,
      Value<bool> isBuiltin,
      Value<String> configJson,
      Value<String?> localDirPath,
      Value<DateTime> installedAt,
      Value<int> rowid,
    });

class $$InstalledPersonasTableFilterComposer
    extends Composer<_$AppDatabase, $InstalledPersonasTable> {
  $$InstalledPersonasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roleType => $composableBuilder(
    column: $table.roleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voiceGender => $composableBuilder(
    column: $table.voiceGender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBuiltin => $composableBuilder(
    column: $table.isBuiltin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDirPath => $composableBuilder(
    column: $table.localDirPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InstalledPersonasTableOrderingComposer
    extends Composer<_$AppDatabase, $InstalledPersonasTable> {
  $$InstalledPersonasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roleType => $composableBuilder(
    column: $table.roleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voiceGender => $composableBuilder(
    column: $table.voiceGender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBuiltin => $composableBuilder(
    column: $table.isBuiltin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDirPath => $composableBuilder(
    column: $table.localDirPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InstalledPersonasTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstalledPersonasTable> {
  $$InstalledPersonasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get roleType =>
      $composableBuilder(column: $table.roleType, builder: (column) => column);

  GeneratedColumn<String> get voiceGender => $composableBuilder(
    column: $table.voiceGender,
    builder: (column) => column,
  );

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBuiltin =>
      $composableBuilder(column: $table.isBuiltin, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDirPath => $composableBuilder(
    column: $table.localDirPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );
}

class $$InstalledPersonasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InstalledPersonasTable,
          InstalledPersona,
          $$InstalledPersonasTableFilterComposer,
          $$InstalledPersonasTableOrderingComposer,
          $$InstalledPersonasTableAnnotationComposer,
          $$InstalledPersonasTableCreateCompanionBuilder,
          $$InstalledPersonasTableUpdateCompanionBuilder,
          (
            InstalledPersona,
            BaseReferences<
              _$AppDatabase,
              $InstalledPersonasTable,
              InstalledPersona
            >,
          ),
          InstalledPersona,
          PrefetchHooks Function()
        > {
  $$InstalledPersonasTableTableManager(
    _$AppDatabase db,
    $InstalledPersonasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstalledPersonasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstalledPersonasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstalledPersonasTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> roleType = const Value.absent(),
                Value<String> voiceGender = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<bool> isBuiltin = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<String?> localDirPath = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledPersonasCompanion(
                id: id,
                name: name,
                roleType: roleType,
                voiceGender: voiceGender,
                languageCode: languageCode,
                isBuiltin: isBuiltin,
                configJson: configJson,
                localDirPath: localDirPath,
                installedAt: installedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String roleType,
                required String voiceGender,
                Value<String> languageCode = const Value.absent(),
                Value<bool> isBuiltin = const Value.absent(),
                required String configJson,
                Value<String?> localDirPath = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledPersonasCompanion.insert(
                id: id,
                name: name,
                roleType: roleType,
                voiceGender: voiceGender,
                languageCode: languageCode,
                isBuiltin: isBuiltin,
                configJson: configJson,
                localDirPath: localDirPath,
                installedAt: installedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InstalledPersonasTable, InstalledPersona>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $InstalledPersonasTable,
                    InstalledPersona
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InstalledPersonasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InstalledPersonasTable,
      InstalledPersona,
      $$InstalledPersonasTableFilterComposer,
      $$InstalledPersonasTableOrderingComposer,
      $$InstalledPersonasTableAnnotationComposer,
      $$InstalledPersonasTableCreateCompanionBuilder,
      $$InstalledPersonasTableUpdateCompanionBuilder,
      (
        InstalledPersona,
        BaseReferences<
          _$AppDatabase,
          $InstalledPersonasTable,
          InstalledPersona
        >,
      ),
      InstalledPersona,
      PrefetchHooks Function()
    >;
typedef $$InstalledPetsTableCreateCompanionBuilder =
    InstalledPetsCompanion Function({
      required String id,
      required String name,
      Value<bool> isBuiltin,
      Value<bool> isCustom,
      required String configJson,
      Value<String?> localDirPath,
      Value<DateTime> installedAt,
      Value<int> rowid,
    });
typedef $$InstalledPetsTableUpdateCompanionBuilder =
    InstalledPetsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<bool> isBuiltin,
      Value<bool> isCustom,
      Value<String> configJson,
      Value<String?> localDirPath,
      Value<DateTime> installedAt,
      Value<int> rowid,
    });

class $$InstalledPetsTableFilterComposer
    extends Composer<_$AppDatabase, $InstalledPetsTable> {
  $$InstalledPetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBuiltin => $composableBuilder(
    column: $table.isBuiltin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDirPath => $composableBuilder(
    column: $table.localDirPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InstalledPetsTableOrderingComposer
    extends Composer<_$AppDatabase, $InstalledPetsTable> {
  $$InstalledPetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBuiltin => $composableBuilder(
    column: $table.isBuiltin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDirPath => $composableBuilder(
    column: $table.localDirPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InstalledPetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstalledPetsTable> {
  $$InstalledPetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isBuiltin =>
      $composableBuilder(column: $table.isBuiltin, builder: (column) => column);

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDirPath => $composableBuilder(
    column: $table.localDirPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );
}

class $$InstalledPetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InstalledPetsTable,
          InstalledPet,
          $$InstalledPetsTableFilterComposer,
          $$InstalledPetsTableOrderingComposer,
          $$InstalledPetsTableAnnotationComposer,
          $$InstalledPetsTableCreateCompanionBuilder,
          $$InstalledPetsTableUpdateCompanionBuilder,
          (
            InstalledPet,
            BaseReferences<_$AppDatabase, $InstalledPetsTable, InstalledPet>,
          ),
          InstalledPet,
          PrefetchHooks Function()
        > {
  $$InstalledPetsTableTableManager(_$AppDatabase db, $InstalledPetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstalledPetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstalledPetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstalledPetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isBuiltin = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<String?> localDirPath = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledPetsCompanion(
                id: id,
                name: name,
                isBuiltin: isBuiltin,
                isCustom: isCustom,
                configJson: configJson,
                localDirPath: localDirPath,
                installedAt: installedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<bool> isBuiltin = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                required String configJson,
                Value<String?> localDirPath = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledPetsCompanion.insert(
                id: id,
                name: name,
                isBuiltin: isBuiltin,
                isCustom: isCustom,
                configJson: configJson,
                localDirPath: localDirPath,
                installedAt: installedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InstalledPetsTable, InstalledPet>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $InstalledPetsTable,
                    InstalledPet
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InstalledPetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InstalledPetsTable,
      InstalledPet,
      $$InstalledPetsTableFilterComposer,
      $$InstalledPetsTableOrderingComposer,
      $$InstalledPetsTableAnnotationComposer,
      $$InstalledPetsTableCreateCompanionBuilder,
      $$InstalledPetsTableUpdateCompanionBuilder,
      (
        InstalledPet,
        BaseReferences<_$AppDatabase, $InstalledPetsTable, InstalledPet>,
      ),
      InstalledPet,
      PrefetchHooks Function()
    >;
typedef $$VoiceClipsTableCreateCompanionBuilder = VoiceClipsCompanion Function({
  required String id,
  required String personaId,
  Value<String> languageCode,
  required String triggerTag,
  Value<String> toneVariant,
  required String transcript,
  required String localFilePath,
  Value<int> durationMs,
  Value<DateTime?> lastPlayedAt,
  Value<int> rowid,
});
typedef $$VoiceClipsTableUpdateCompanionBuilder = VoiceClipsCompanion Function({
  Value<String> id,
  Value<String> personaId,
  Value<String> languageCode,
  Value<String> triggerTag,
  Value<String> toneVariant,
  Value<String> transcript,
  Value<String> localFilePath,
  Value<int> durationMs,
  Value<DateTime?> lastPlayedAt,
  Value<int> rowid,
});

class $$VoiceClipsTableFilterComposer
    extends Composer<_$AppDatabase, $VoiceClipsTable> {
  $$VoiceClipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personaId => $composableBuilder(
    column: $table.personaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggerTag => $composableBuilder(
    column: $table.triggerTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toneVariant => $composableBuilder(
    column: $table.toneVariant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VoiceClipsTableOrderingComposer
    extends Composer<_$AppDatabase, $VoiceClipsTable> {
  $$VoiceClipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personaId => $composableBuilder(
    column: $table.personaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggerTag => $composableBuilder(
    column: $table.triggerTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toneVariant => $composableBuilder(
    column: $table.toneVariant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VoiceClipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VoiceClipsTable> {
  $$VoiceClipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get personaId =>
      $composableBuilder(column: $table.personaId, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get triggerTag => $composableBuilder(
    column: $table.triggerTag,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toneVariant => $composableBuilder(
    column: $table.toneVariant,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => column,
  );
}

class $$VoiceClipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VoiceClipsTable,
          VoiceClip,
          $$VoiceClipsTableFilterComposer,
          $$VoiceClipsTableOrderingComposer,
          $$VoiceClipsTableAnnotationComposer,
          $$VoiceClipsTableCreateCompanionBuilder,
          $$VoiceClipsTableUpdateCompanionBuilder,
          (
            VoiceClip,
            BaseReferences<_$AppDatabase, $VoiceClipsTable, VoiceClip>,
          ),
          VoiceClip,
          PrefetchHooks Function()
        > {
  $$VoiceClipsTableTableManager(_$AppDatabase db, $VoiceClipsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VoiceClipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VoiceClipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VoiceClipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> personaId = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> triggerTag = const Value.absent(),
                Value<String> toneVariant = const Value.absent(),
                Value<String> transcript = const Value.absent(),
                Value<String> localFilePath = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<DateTime?> lastPlayedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VoiceClipsCompanion(
                id: id,
                personaId: personaId,
                languageCode: languageCode,
                triggerTag: triggerTag,
                toneVariant: toneVariant,
                transcript: transcript,
                localFilePath: localFilePath,
                durationMs: durationMs,
                lastPlayedAt: lastPlayedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String personaId,
                Value<String> languageCode = const Value.absent(),
                required String triggerTag,
                Value<String> toneVariant = const Value.absent(),
                required String transcript,
                required String localFilePath,
                Value<int> durationMs = const Value.absent(),
                Value<DateTime?> lastPlayedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VoiceClipsCompanion.insert(
                id: id,
                personaId: personaId,
                languageCode: languageCode,
                triggerTag: triggerTag,
                toneVariant: toneVariant,
                transcript: transcript,
                localFilePath: localFilePath,
                durationMs: durationMs,
                lastPlayedAt: lastPlayedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VoiceClipsTable, VoiceClip>(table),
                  BaseReferences<_$AppDatabase, $VoiceClipsTable, VoiceClip>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VoiceClipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VoiceClipsTable,
      VoiceClip,
      $$VoiceClipsTableFilterComposer,
      $$VoiceClipsTableOrderingComposer,
      $$VoiceClipsTableAnnotationComposer,
      $$VoiceClipsTableCreateCompanionBuilder,
      $$VoiceClipsTableUpdateCompanionBuilder,
      (VoiceClip, BaseReferences<_$AppDatabase, $VoiceClipsTable, VoiceClip>),
      VoiceClip,
      PrefetchHooks Function()
    >;
typedef $$ChatMessagesTableCreateCompanionBuilder =
    ChatMessagesCompanion Function({
      Value<int> id,
      required String petId,
      required String personaId,
      required String sender,
      required String content,
      Value<String> moodTag,
      Value<String?> suggestedActionType,
      Value<String?> suggestedActionLabel,
      Value<DateTime> createdAt,
    });
typedef $$ChatMessagesTableUpdateCompanionBuilder =
    ChatMessagesCompanion Function({
      Value<int> id,
      Value<String> petId,
      Value<String> personaId,
      Value<String> sender,
      Value<String> content,
      Value<String> moodTag,
      Value<String?> suggestedActionType,
      Value<String?> suggestedActionLabel,
      Value<DateTime> createdAt,
    });

class $$ChatMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personaId => $composableBuilder(
    column: $table.personaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moodTag => $composableBuilder(
    column: $table.moodTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestedActionType => $composableBuilder(
    column: $table.suggestedActionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestedActionLabel => $composableBuilder(
    column: $table.suggestedActionLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personaId => $composableBuilder(
    column: $table.personaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moodTag => $composableBuilder(
    column: $table.moodTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestedActionType => $composableBuilder(
    column: $table.suggestedActionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestedActionLabel => $composableBuilder(
    column: $table.suggestedActionLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get personaId =>
      $composableBuilder(column: $table.personaId, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get moodTag =>
      $composableBuilder(column: $table.moodTag, builder: (column) => column);

  GeneratedColumn<String> get suggestedActionType => $composableBuilder(
    column: $table.suggestedActionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get suggestedActionLabel => $composableBuilder(
    column: $table.suggestedActionLabel,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ChatMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatMessagesTable,
          ChatMessage,
          $$ChatMessagesTableFilterComposer,
          $$ChatMessagesTableOrderingComposer,
          $$ChatMessagesTableAnnotationComposer,
          $$ChatMessagesTableCreateCompanionBuilder,
          $$ChatMessagesTableUpdateCompanionBuilder,
          (
            ChatMessage,
            BaseReferences<_$AppDatabase, $ChatMessagesTable, ChatMessage>,
          ),
          ChatMessage,
          PrefetchHooks Function()
        > {
  $$ChatMessagesTableTableManager(_$AppDatabase db, $ChatMessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> personaId = const Value.absent(),
                Value<String> sender = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> moodTag = const Value.absent(),
                Value<String?> suggestedActionType = const Value.absent(),
                Value<String?> suggestedActionLabel = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ChatMessagesCompanion(
                id: id,
                petId: petId,
                personaId: personaId,
                sender: sender,
                content: content,
                moodTag: moodTag,
                suggestedActionType: suggestedActionType,
                suggestedActionLabel: suggestedActionLabel,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String petId,
                required String personaId,
                required String sender,
                required String content,
                Value<String> moodTag = const Value.absent(),
                Value<String?> suggestedActionType = const Value.absent(),
                Value<String?> suggestedActionLabel = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ChatMessagesCompanion.insert(
                id: id,
                petId: petId,
                personaId: personaId,
                sender: sender,
                content: content,
                moodTag: moodTag,
                suggestedActionType: suggestedActionType,
                suggestedActionLabel: suggestedActionLabel,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChatMessagesTable, ChatMessage>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ChatMessagesTable,
                    ChatMessage
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatMessagesTable,
      ChatMessage,
      $$ChatMessagesTableFilterComposer,
      $$ChatMessagesTableOrderingComposer,
      $$ChatMessagesTableAnnotationComposer,
      $$ChatMessagesTableCreateCompanionBuilder,
      $$ChatMessagesTableUpdateCompanionBuilder,
      (
        ChatMessage,
        BaseReferences<_$AppDatabase, $ChatMessagesTable, ChatMessage>,
      ),
      ChatMessage,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$DailyRoutineBlocksTableTableManager get dailyRoutineBlocks =>
      $$DailyRoutineBlocksTableTableManager(_db, _db.dailyRoutineBlocks);
  $$AlarmsTableTableManager get alarms =>
      $$AlarmsTableTableManager(_db, _db.alarms);
  $$TodosTableTableManager get todos =>
      $$TodosTableTableManager(_db, _db.todos);
  $$MoodCheckinsTableTableManager get moodCheckins =>
      $$MoodCheckinsTableTableManager(_db, _db.moodCheckins);
  $$PersonalBaselinesTableTableManager get personalBaselines =>
      $$PersonalBaselinesTableTableManager(_db, _db.personalBaselines);
  $$BehavioralEventsTableTableManager get behavioralEvents =>
      $$BehavioralEventsTableTableManager(_db, _db.behavioralEvents);
  $$CompanionInteractionsTableTableManager get companionInteractions =>
      $$CompanionInteractionsTableTableManager(_db, _db.companionInteractions);
  $$InstalledThemesTableTableManager get installedThemes =>
      $$InstalledThemesTableTableManager(_db, _db.installedThemes);
  $$InstalledPersonasTableTableManager get installedPersonas =>
      $$InstalledPersonasTableTableManager(_db, _db.installedPersonas);
  $$InstalledPetsTableTableManager get installedPets =>
      $$InstalledPetsTableTableManager(_db, _db.installedPets);
  $$VoiceClipsTableTableManager get voiceClips =>
      $$VoiceClipsTableTableManager(_db, _db.voiceClips);
  $$ChatMessagesTableTableManager get chatMessages =>
      $$ChatMessagesTableTableManager(_db, _db.chatMessages);
}
