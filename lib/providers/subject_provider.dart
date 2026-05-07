// Subject provider - manages subject and topic state using Provider
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/subject_model.dart';
import '../models/topic_model.dart';
import '../services/hive_service.dart';

const _uuid = Uuid();

/// Color palette for subjects (hex strings without #)
const List<String> subjectColors = [
  '6C63FF', // Indigo
  'FF6584', // Pink
  '43AA8B', // Teal
  'F4A261', // Orange
  '4CC9F0', // Sky Blue
  'A8DADC', // Mint
  'E76F51', // Coral
  '7B2D8B', // Purple
];

class SubjectProvider extends ChangeNotifier {
  List<SubjectModel> _subjects = [];
  List<TopicModel> _topics = [];

  List<SubjectModel> get subjects => List.unmodifiable(_subjects);
  List<TopicModel> get topics => List.unmodifiable(_topics);

  /// Load all data from Hive on startup
  void loadData() {
    _subjects = HiveService.getAllSubjects();
    _subjects.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _topics = HiveService.getAllTopics();
    notifyListeners();
  }

  // ─── Subject operations ───────────────────────────────────────────────────

  Future<void> addSubject(String name) async {
    final colorIndex = _subjects.length % subjectColors.length;
    final subject = SubjectModel(
      id: _uuid.v4(),
      name: name,
      colorHex: subjectColors[colorIndex],
      createdAt: DateTime.now(),
    );
    await HiveService.addSubject(subject);
    _subjects.add(subject);
    notifyListeners();
  }

  Future<void> updateSubject(String id, String newName) async {
    final index = _subjects.indexWhere((s) => s.id == id);
    if (index == -1) return;
    _subjects[index].name = newName;
    await HiveService.updateSubject(_subjects[index]);
    notifyListeners();
  }

  Future<void> deleteSubject(String id) async {
    await HiveService.deleteSubject(id);
    _subjects.removeWhere((s) => s.id == id);
    _topics.removeWhere((t) => t.subjectId == id);
    notifyListeners();
  }

  // ─── Topic operations ─────────────────────────────────────────────────────

  List<TopicModel> getTopicsForSubject(String subjectId) =>
      _topics.where((t) => t.subjectId == subjectId).toList();

  Future<void> addTopic({
    required String subjectId,
    required String name,
    required double estimatedHours,
    String? notes,
  }) async {
    final topic = TopicModel(
      id: _uuid.v4(),
      subjectId: subjectId,
      name: name,
      estimatedHours: estimatedHours,
      status: TopicStatus.notStarted,
      createdAt: DateTime.now(),
      notes: notes,
    );
    await HiveService.addTopic(topic);
    _topics.add(topic);
    notifyListeners();
  }

  Future<void> updateTopic(TopicModel updated) async {
    final index = _topics.indexWhere((t) => t.id == updated.id);
    if (index == -1) return;
    _topics[index] = updated;
    await HiveService.updateTopic(updated);
    notifyListeners();
  }

  Future<void> updateTopicStatus(String topicId, TopicStatus status) async {
    final index = _topics.indexWhere((t) => t.id == topicId);
    if (index == -1) return;
    _topics[index].status = status;
    await HiveService.updateTopic(_topics[index]);
    notifyListeners();
  }

  Future<void> deleteTopic(String id) async {
    await HiveService.deleteTopic(id);
    _topics.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // ─── Progress calculations ─────────────────────────────────────────────────

  /// Total topics count
  int get totalTopics => _topics.length;

  /// Count of completed topics
  int get completedTopics =>
      _topics.where((t) => t.status == TopicStatus.completed).length;

  /// Count of in-progress topics
  int get inProgressTopics =>
      _topics.where((t) => t.status == TopicStatus.inProgress).length;

  /// Count of pending (not started) topics
  int get pendingTopics =>
      _topics.where((t) => t.status == TopicStatus.notStarted).length;

  /// Completion percentage for a specific subject (0.0 to 1.0)
  double completionForSubject(String subjectId) {
    final subjectTopics = getTopicsForSubject(subjectId);
    if (subjectTopics.isEmpty) return 0.0;
    final completed =
        subjectTopics.where((t) => t.status == TopicStatus.completed).length;
    return completed / subjectTopics.length;
  }

  /// Overall completion across all subjects (0.0 to 1.0)
  double get overallCompletion {
    if (_topics.isEmpty) return 0.0;
    return completedTopics / _topics.length;
  }

  /// Subject with the lowest completion % (for smart suggestions)
  SubjectModel? get leastCompletedSubject {
    if (_subjects.isEmpty) return null;
    SubjectModel? least;
    double leastPct = double.infinity;
    for (final s in _subjects) {
      final pct = completionForSubject(s.id);
      if (pct < leastPct) {
        leastPct = pct;
        least = s;
      }
    }
    return least;
  }

  /// Next suggested topic to study
  TopicModel? get suggestedNextTopic {
    final leastSubject = leastCompletedSubject;
    if (leastSubject == null) return null;
    final pending = getTopicsForSubject(leastSubject.id)
        .where((t) => t.status != TopicStatus.completed)
        .toList();
    if (pending.isEmpty) return null;
    // Prefer in-progress over not started
    final inProgress =
        pending.where((t) => t.status == TopicStatus.inProgress).toList();
    return inProgress.isNotEmpty ? inProgress.first : pending.first;
  }
}
