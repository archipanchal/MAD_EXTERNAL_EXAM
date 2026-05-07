// Schedule provider - manages study session scheduling state
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/schedule_model.dart';
import '../services/hive_service.dart';

const _uuid = Uuid();

class ScheduleProvider extends ChangeNotifier {
  List<ScheduleModel> _schedules = [];

  List<ScheduleModel> get schedules => List.unmodifiable(_schedules);

  /// Load all schedules from Hive
  void loadData() {
    _schedules = HiveService.getAllSchedules();
    _schedules.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
    notifyListeners();
  }

  /// Get schedules for a specific date
  List<ScheduleModel> getSchedulesForDate(DateTime date) {
    return _schedules.where((s) {
      return s.scheduledDate.year == date.year &&
          s.scheduledDate.month == date.month &&
          s.scheduledDate.day == date.day;
    }).toList();
  }

  /// Get today's schedules
  List<ScheduleModel> get todaySchedules => getSchedulesForDate(DateTime.now());

  /// Get upcoming schedules (today and future)
  List<ScheduleModel> get upcomingSchedules {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _schedules.where((s) {
      final schedDate = DateTime(
        s.scheduledDate.year,
        s.scheduledDate.month,
        s.scheduledDate.day,
      );
      return schedDate.isAtSameMomentAs(today) || schedDate.isAfter(today);
    }).toList();
  }

  /// Add a new schedule
  Future<void> addSchedule({
    required String subjectId,
    required String subjectName,
    required String topicId,
    required String topicName,
    required DateTime date,
    required String time,
    required double duration,
  }) async {
    final schedule = ScheduleModel(
      id: _uuid.v4(),
      subjectId: subjectId,
      subjectName: subjectName,
      topicId: topicId,
      topicName: topicName,
      scheduledDate: date,
      scheduledTime: time,
      durationHours: duration,
      isCompleted: false,
      createdAt: DateTime.now(),
    );
    await HiveService.addSchedule(schedule);
    _schedules.add(schedule);
    _schedules.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
    notifyListeners();
  }

  /// Toggle completion status of a schedule
  Future<void> toggleComplete(String id) async {
    final index = _schedules.indexWhere((s) => s.id == id);
    if (index == -1) return;
    _schedules[index].isCompleted = !_schedules[index].isCompleted;
    await HiveService.updateSchedule(_schedules[index]);
    notifyListeners();
  }

  /// Delete a schedule
  Future<void> deleteSchedule(String id) async {
    await HiveService.deleteSchedule(id);
    _schedules.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  /// Total study hours scheduled
  double get totalScheduledHours =>
      _schedules.fold(0.0, (sum, s) => sum + s.durationHours);

  /// Completed sessions count
  int get completedSessionsCount =>
      _schedules.where((s) => s.isCompleted).length;
}
