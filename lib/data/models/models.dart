import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

class Habit extends HiveObject {
  String id;
  String name;
  String type; // 'build', 'break', 'timed'
  String timeSlotId;
  String frequency;
  String? note;
  String iconName;
  int colorValue;
  bool isPaused;
  DateTime startDate;
  String soundAsset;
  int durationMinutes;

  Habit({
    required this.name,
    required this.type,
    required this.timeSlotId,
    required this.frequency,
    this.note,
    required this.iconName,
    required this.colorValue,
    this.isPaused = false,
    required this.startDate,
    this.soundAsset = 'default',
    this.durationMinutes = 0,
    String? id,
  }) : id = id ?? const Uuid().v4();
}

class ShiftModel extends HiveObject {
  String shiftType;
  int startHour;
  int startMinute;
  int daysOn;
  int daysOff;
  DateTime patternStartDate;

  ShiftModel({
    required this.shiftType,
    required this.startHour,
    required this.startMinute,
    this.daysOn = 0,
    this.daysOff = 0,
    DateTime? patternStartDate,
  }) : patternStartDate = patternStartDate ?? DateTime.now();
  
  bool get isStandardWeek => daysOn == 0 && daysOff == 0;
}

class UserProfile extends HiveObject {
  String role;
  ShiftModel? shift;
  bool onboardingComplete;

  UserProfile({
    required this.role,
    this.shift,
    this.onboardingComplete = false,
  });
}

class HabitCompletion extends HiveObject {
  String habitId;
  DateTime completedAt;
  DateTime targetDate;

  HabitCompletion({
    required this.habitId,
    required this.completedAt,
    required this.targetDate,
  });
}

class LifeScore extends HiveObject {
  DateTime weekStartDate;
  double mind;
  double body;
  double work;

  LifeScore({required this.weekStartDate, required this.mind, required this.body, required this.work});
}

// Manual Hive Adapters
class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 0;

  @override
  Habit read(BinaryReader reader) {
    return Habit(
      id: reader.readString(),
      name: reader.readString(),
      type: reader.readString(),
      timeSlotId: reader.readString(),
      frequency: reader.readString(),
      note: reader.read(), // nullable
      iconName: reader.readString(),
      colorValue: reader.readInt(),
      isPaused: reader.readBool(),
      startDate: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      soundAsset: reader.readString(),
      durationMinutes: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.type);
    writer.writeString(obj.timeSlotId);
    writer.writeString(obj.frequency);
    writer.write(obj.note);
    writer.writeString(obj.iconName);
    writer.writeInt(obj.colorValue);
    writer.writeBool(obj.isPaused);
    writer.writeInt(obj.startDate.millisecondsSinceEpoch);
    writer.writeString(obj.soundAsset);
    writer.writeInt(obj.durationMinutes);
  }
}

class ShiftModelAdapter extends TypeAdapter<ShiftModel> {
  @override
  final int typeId = 1;

  @override
  ShiftModel read(BinaryReader reader) {
    return ShiftModel(
      shiftType: reader.readString(),
      startHour: reader.readInt(),
      startMinute: reader.readInt(),
      daysOn: reader.readInt(),
      daysOff: reader.readInt(),
      patternStartDate: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, ShiftModel obj) {
    writer.writeString(obj.shiftType);
    writer.writeInt(obj.startHour);
    writer.writeInt(obj.startMinute);
    writer.writeInt(obj.daysOn);
    writer.writeInt(obj.daysOff);
    writer.writeInt(obj.patternStartDate.millisecondsSinceEpoch);
  }
}

class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 2;

  @override
  UserProfile read(BinaryReader reader) {
    return UserProfile(
      role: reader.readString(),
      shift: reader.read(), // nullable
      onboardingComplete: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer.writeString(obj.role);
    writer.write(obj.shift);
    writer.writeBool(obj.onboardingComplete);
  }
}

class HabitCompletionAdapter extends TypeAdapter<HabitCompletion> {
  @override
  final int typeId = 3;

  @override
  HabitCompletion read(BinaryReader reader) {
    return HabitCompletion(
      habitId: reader.readString(),
      completedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      targetDate: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, HabitCompletion obj) {
    writer.writeString(obj.habitId);
    writer.writeInt(obj.completedAt.millisecondsSinceEpoch);
    writer.writeInt(obj.targetDate.millisecondsSinceEpoch);
  }
}

class LifeScoreAdapter extends TypeAdapter<LifeScore> {
  @override
  final int typeId = 4;

  @override
  LifeScore read(BinaryReader reader) {
    return LifeScore(
      weekStartDate: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      mind: reader.readDouble(),
      body: reader.readDouble(),
      work: reader.readDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, LifeScore obj) {
    writer.writeInt(obj.weekStartDate.millisecondsSinceEpoch);
    writer.writeDouble(obj.mind);
    writer.writeDouble(obj.body);
    writer.writeDouble(obj.work);
  }
}
