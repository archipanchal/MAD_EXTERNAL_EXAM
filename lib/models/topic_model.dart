// Topic model - represents a study topic under a subject
import 'package:hive/hive.dart';

part 'topic_model.g.dart';

/// Topic status enum stored as integer in Hive
@HiveType(typeId: 1)
enum TopicStatus {
  @HiveField(0)
  notStarted,

  @HiveField(1)
  inProgress,

  @HiveField(2)
  completed,
}

@HiveType(typeId: 2)
class TopicModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String subjectId;

  @HiveField(2)
  late String name;

  @HiveField(3)
  late double estimatedHours; // Estimated study time in hours

  @HiveField(4)
  late TopicStatus status;

  @HiveField(5)
  late DateTime createdAt;

  @HiveField(6)
  String? notes;

  TopicModel({
    required this.id,
    required this.subjectId,
    required this.name,
    required this.estimatedHours,
    required this.status,
    required this.createdAt,
    this.notes,
  });
}
