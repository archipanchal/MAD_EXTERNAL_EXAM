// Hive service - initializes Hive boxes and provides CRUD operations
import 'package:hive_flutter/hive_flutter.dart';
import '../models/subject_model.dart';
import '../models/topic_model.dart';
import '../models/schedule_model.dart';
import 'user_service.dart'; // for the settings box

class HiveService {
  static const String subjectBoxName = 'subjects';
  static const String topicBoxName = 'topics';
  static const String scheduleBoxName = 'schedules';

  // Initialize Hive and open all boxes
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(SubjectModelAdapter());
    Hive.registerAdapter(TopicStatusAdapter());
    Hive.registerAdapter(TopicModelAdapter());
    Hive.registerAdapter(ScheduleModelAdapter());

    // Open boxes
    await Hive.openBox<SubjectModel>(subjectBoxName);
    await Hive.openBox<TopicModel>(topicBoxName);
    await Hive.openBox<ScheduleModel>(scheduleBoxName);
    await UserService.openBox(); // settings box for username storage
  }

  // ─── Subject CRUD ───────────────────────────────────────────────────────────

  static Box<SubjectModel> get subjectBox =>
      Hive.box<SubjectModel>(subjectBoxName);

  static List<SubjectModel> getAllSubjects() => subjectBox.values.toList();

  static Future<void> addSubject(SubjectModel subject) async {
    await subjectBox.put(subject.id, subject);
  }

  static Future<void> updateSubject(SubjectModel subject) async {
    await subjectBox.put(subject.id, subject);
  }

  static Future<void> deleteSubject(String id) async {
    await subjectBox.delete(id);
    // Also delete all topics under this subject
    final topicsToDelete = topicBox.values
        .where((t) => t.subjectId == id)
        .map((t) => t.id)
        .toList();
    await topicBox.deleteAll(topicsToDelete);
    // Delete schedules for this subject
    final schedulesToDelete = scheduleBox.values
        .where((s) => s.subjectId == id)
        .map((s) => s.id)
        .toList();
    await scheduleBox.deleteAll(schedulesToDelete);
  }

  // ─── Topic CRUD ─────────────────────────────────────────────────────────────

  static Box<TopicModel> get topicBox => Hive.box<TopicModel>(topicBoxName);

  static List<TopicModel> getAllTopics() => topicBox.values.toList();

  static List<TopicModel> getTopicsForSubject(String subjectId) =>
      topicBox.values.where((t) => t.subjectId == subjectId).toList();

  static Future<void> addTopic(TopicModel topic) async {
    await topicBox.put(topic.id, topic);
  }

  static Future<void> updateTopic(TopicModel topic) async {
    await topicBox.put(topic.id, topic);
  }

  static Future<void> deleteTopic(String id) async {
    await topicBox.delete(id);
    // Also delete related schedules
    final schedulesToDelete = scheduleBox.values
        .where((s) => s.topicId == id)
        .map((s) => s.id)
        .toList();
    await scheduleBox.deleteAll(schedulesToDelete);
  }

  // ─── Schedule CRUD ──────────────────────────────────────────────────────────

  static Box<ScheduleModel> get scheduleBox =>
      Hive.box<ScheduleModel>(scheduleBoxName);

  static List<ScheduleModel> getAllSchedules() =>
      scheduleBox.values.toList();

  static List<ScheduleModel> getSchedulesForDate(DateTime date) {
    return scheduleBox.values.where((s) {
      return s.scheduledDate.year == date.year &&
          s.scheduledDate.month == date.month &&
          s.scheduledDate.day == date.day;
    }).toList();
  }

  static Future<void> addSchedule(ScheduleModel schedule) async {
    await scheduleBox.put(schedule.id, schedule);
  }

  static Future<void> updateSchedule(ScheduleModel schedule) async {
    await scheduleBox.put(schedule.id, schedule);
  }

  static Future<void> deleteSchedule(String id) async {
    await scheduleBox.delete(id);
  }
}
