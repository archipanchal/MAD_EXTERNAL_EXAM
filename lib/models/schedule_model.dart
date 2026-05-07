// Schedule model - stores a planned study session
import 'package:hive/hive.dart';

part 'schedule_model.g.dart';

@HiveType(typeId: 3)
class ScheduleModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String subjectId;

  @HiveField(2)
  late String subjectName; // Denormalized for display

  @HiveField(3)
  late String topicId;

  @HiveField(4)
  late String topicName; // Denormalized for display

  @HiveField(5)
  late DateTime scheduledDate;

  @HiveField(6)
  late String scheduledTime; // e.g. "09:00 AM"

  @HiveField(7)
  late double durationHours;

  @HiveField(8)
  late bool isCompleted;

  @HiveField(9)
  late DateTime createdAt;

  ScheduleModel({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.topicId,
    required this.topicName,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.durationHours,
    required this.isCompleted,
    required this.createdAt,
  });
}
