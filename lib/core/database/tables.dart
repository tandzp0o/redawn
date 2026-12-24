import 'package:drift/drift.dart';

class UserProfiles extends Table {
  IntColumn get id => integer()();
  TextColumn get nickname => text().withDefault(const Constant('Bạn'))();
  TextColumn get userPronoun => text().withDefault(const Constant('bạn'))();
  TextColumn get companionPronoun =>
      text().withDefault(const Constant('mình'))();
  TextColumn get userGender =>
      text().withDefault(const Constant('unspecified'))();
  IntColumn get userAge => integer().withDefault(const Constant(22))();
  BoolColumn get useCustomPronouns =>
      boolean().withDefault(const Constant(false))();
  TextColumn get chronotype =>
      text().withDefault(const Constant('balanced'))();
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get outputMode => text().withDefault(const Constant('both'))();
  BoolColumn get autoTextOnSilent =>
      boolean().withDefault(const Constant(true))();
  TextColumn get activeThemeId =>
      text().withDefault(const Constant('warm_cream'))();
  TextColumn get activePersonaId =>
      text().withDefault(const Constant('gentle_female'))();
  TextColumn get activePetId =>
      text().withDefault(const Constant('gentle_female'))();
  TextColumn get petCustomizationsJson =>
      text().withDefault(const Constant('{}'))();
  BoolColumn get overlayEnabled =>
      boolean().withDefault(const Constant(false))();
  RealColumn get overlaySize => real().withDefault(const Constant(1.0))();
  RealColumn get overlayOpacity => real().withDefault(const Constant(0.92))();
  TextColumn get overlayEdgeSide =>
      text().withDefault(const Constant('right'))();
  RealColumn get overlayYRatio => real().withDefault(const Constant(0.45))();
  BoolColumn get quietModeEnabled =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get signalAlarmEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get signalTodoEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get signalLateNightEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get signalMoodEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get radioBgmId =>
      text().withDefault(const Constant('morning_piano'))();
  TextColumn get customBgmPath => text().nullable()();
  RealColumn get radioBgmVolume => real().withDefault(const Constant(0.28))();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class DailyRoutineBlocks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get dayType => text()(); // 'weekday' | 'weekend'
  TextColumn get blockType => text()();
  TextColumn get label => text()();
  IntColumn get startMinute => integer()();
  IntColumn get endMinute => integer()();
  BoolColumn get strictDnd => boolean().withDefault(const Constant(false))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
}

class Alarms extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text().withDefault(const Constant('Báo thức'))();
  IntColumn get hour => integer()();
  IntColumn get minute => integer()();
  TextColumn get repeatDaysJson => text().withDefault(const Constant('[]'))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get ringtoneAsset =>
      text().withDefault(const Constant('assets/audio/rings/morning_chime.wav'))();
  TextColumn get personaId => text().nullable()();
  BoolColumn get readTodosAfter =>
      boolean().withDefault(const Constant(true))();
  IntColumn get snoozeMinutes => integer().withDefault(const Constant(5))();
  RealColumn get volume => real().withDefault(const Constant(0.85))();
  IntColumn get fadeInSeconds => integer().withDefault(const Constant(8))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class Todos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get reminderTime => dateTime().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(2))();
  TextColumn get effortTag => text().withDefault(const Constant('normal'))();
  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant(false))();
  IntColumn get rescheduleCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class MoodCheckins extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get moodCode => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class PersonalBaselines extends Table {
  TextColumn get metricKey => text()();
  RealColumn get emaValue => real()();
  IntColumn get sampleCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {metricKey};
}

class BehavioralEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get eventType => text()();
  IntColumn get scoreDelta => integer().withDefault(const Constant(0))();
  TextColumn get contextJson => text().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class CompanionInteractions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get personaId => text()();
  TextColumn get triggerReason => text()();
  TextColumn get messageKey => text()();
  TextColumn get deliveryMode => text()();
  IntColumn get hourBucket => integer()();
  IntColumn get fatigueScore => integer().withDefault(const Constant(0))();
  TextColumn get feedback => text().withDefault(const Constant('none'))();
  TextColumn get explanation => text().withDefault(const Constant(''))();
  DateTimeColumn get shownAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class InstalledThemes extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get isBuiltin => boolean().withDefault(const Constant(false))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  TextColumn get configJson => text()();
  TextColumn get localDirPath => text().nullable()();
  DateTimeColumn get installedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class InstalledPersonas extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get roleType => text()();
  TextColumn get voiceGender => text()();
  TextColumn get languageCode => text().withDefault(const Constant('vi'))();
  BoolColumn get isBuiltin => boolean().withDefault(const Constant(false))();
  TextColumn get configJson => text()();
  TextColumn get localDirPath => text().nullable()();
  DateTimeColumn get installedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class InstalledPets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get isBuiltin => boolean().withDefault(const Constant(false))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  TextColumn get configJson => text()();
  TextColumn get localDirPath => text().nullable()();
  DateTimeColumn get installedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class VoiceClips extends Table {
  TextColumn get id => text()();
  TextColumn get personaId => text()();
  TextColumn get languageCode => text().withDefault(const Constant('vi'))();
  TextColumn get triggerTag => text()();
  TextColumn get toneVariant => text().withDefault(const Constant('default'))();
  TextColumn get transcript => text()();
  TextColumn get localFilePath => text()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastPlayedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ChatMessages extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get petId => text()();
  TextColumn get personaId => text()();
  TextColumn get sender => text()(); // 'user' | 'companion'
  TextColumn get content => text()();
  TextColumn get moodTag => text().withDefault(const Constant('general'))();
  TextColumn get suggestedActionType => text().nullable()();
  TextColumn get suggestedActionLabel => text().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}
