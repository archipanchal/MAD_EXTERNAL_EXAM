// Progress Tracking Screen - mark topic statuses and view completion
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/topic_model.dart';
import '../providers/subject_provider.dart';
import '../services/app_theme.dart';
import '../widgets/common_widgets.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String? _selectedSubjectId; // null means "All Subjects"

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Progress Tracker')),
      body: Consumer<SubjectProvider>(
        builder: (context, provider, _) {
          final subjects = provider.subjects;

          if (subjects.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.bar_chart_rounded,
              title: 'No Subjects Found',
              subtitle:
                  'Add subjects and topics to start tracking your progress.',
            );
          }

          // Filter topics based on selected subject
          final filteredTopics = _selectedSubjectId == null
              ? provider.topics
              : provider.getTopicsForSubject(_selectedSubjectId!);

          return Column(
            children: [
              // ── Stats Header ──
              _ProgressHeader(provider: provider),

              // ── Subject Filter Chips ──
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    // "All" chip
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('All'),
                        selected: _selectedSubjectId == null,
                        onSelected: (_) =>
                            setState(() => _selectedSubjectId = null),
                        backgroundColor: AppTheme.borderColor.withOpacity(0.5),
                        selectedColor: AppTheme.primaryLight,
                        checkmarkColor: AppTheme.primary,
                        labelStyle: TextStyle(
                          color: _selectedSubjectId == null
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                          fontWeight: _selectedSubjectId == null
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    ...subjects.map((s) {
                      final color = AppTheme.hexToColor(s.colorHex);
                      final isSelected = _selectedSubjectId == s.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(s.name),
                          selected: isSelected,
                          onSelected: (_) => setState(
                              () => _selectedSubjectId =
                                  isSelected ? null : s.id),
                          backgroundColor:
                              AppTheme.borderColor.withOpacity(0.5),
                          selectedColor: color.withOpacity(0.15),
                          checkmarkColor: color,
                          labelStyle: TextStyle(
                            color: isSelected ? color : AppTheme.textSecondary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),

              // ── Topics List ──
              Expanded(
                child: filteredTopics.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.topic_rounded,
                        title: 'No Topics Yet',
                        subtitle: _selectedSubjectId != null
                            ? 'This subject has no topics. Go to Subjects to add topics.'
                            : 'Add topics to subjects to track your progress.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredTopics.length,
                        itemBuilder: (context, index) {
                          final topic = filteredTopics[index];
                          // Find the subject name
                          final subject = subjects.firstWhere(
                            (s) => s.id == topic.subjectId,
                            orElse: () => subjects.first,
                          );
                          final subjectColor =
                              AppTheme.hexToColor(subject.colorHex);
                          return _ProgressTopicCard(
                            topic: topic,
                            subjectName: subject.name,
                            subjectColor: subjectColor,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Progress Header ──────────────────────────────────────────────────────────

class _ProgressHeader extends StatelessWidget {
  final SubjectProvider provider;

  const _ProgressHeader({required this.provider});

  @override
  Widget build(BuildContext context) {
    final total = provider.totalTopics;
    final completed = provider.completedTopics;
    final inProgress = provider.inProgressTopics;
    final pending = provider.pendingTopics;
    final pct = provider.overallCompletion;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, Color(0xFF9C8DFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircularProgressWidget(
                progress: pct,
                size: 90,
                color: Colors.white,
                label: 'Done',
                strokeWidth: 8,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Overall Progress',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _MiniStat(
                      label: 'Completed',
                      value: '$completed/$total',
                      color: Colors.greenAccent,
                    ),
                    const SizedBox(height: 6),
                    _MiniStat(
                      label: 'In Progress',
                      value: '$inProgress',
                      color: Colors.yellowAccent,
                    ),
                    const SizedBox(height: 6),
                    _MiniStat(
                      label: 'Not Started',
                      value: '$pending',
                      color: Colors.white60,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ─── Progress Topic Card ──────────────────────────────────────────────────────

class _ProgressTopicCard extends StatelessWidget {
  final TopicModel topic;
  final String subjectName;
  final Color subjectColor;

  const _ProgressTopicCard({
    required this.topic,
    required this.subjectName,
    required this.subjectColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 36,
                decoration: BoxDecoration(
                  color: subjectColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      subjectName,
                      style: TextStyle(
                        fontSize: 12,
                        color: subjectColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: topic.status),
            ],
          ),
          const SizedBox(height: 12),
          // Status selection row
          Row(
            children: TopicStatus.values.map((status) {
              final isSelected = topic.status == status;
              Color btnColor;
              String label;
              IconData icon;
              switch (status) {
                case TopicStatus.notStarted:
                  btnColor = AppTheme.notStartedColor;
                  label = 'Not Started';
                  icon = Icons.radio_button_unchecked;
                  break;
                case TopicStatus.inProgress:
                  btnColor = AppTheme.inProgressColor;
                  label = 'In Progress';
                  icon = Icons.timelapse_rounded;
                  break;
                case TopicStatus.completed:
                  btnColor = AppTheme.completedColor;
                  label = 'Completed';
                  icon = Icons.check_circle_rounded;
                  break;
              }
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () {
                      context
                          .read<SubjectProvider>()
                          .updateTopicStatus(topic.id, status);
                      if (status == TopicStatus.completed) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${topic.name} marked as completed!'),
                            backgroundColor: AppTheme.completedColor,
                          ),
                        );
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? btnColor.withOpacity(0.15)
                            : AppTheme.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? btnColor
                              : AppTheme.borderColor,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(icon,
                              color: isSelected ? btnColor : AppTheme.textSecondary,
                              size: 16),
                          const SizedBox(height: 2),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: isSelected
                                  ? btnColor
                                  : AppTheme.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (topic.estimatedHours > 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.schedule_rounded,
                    size: 12, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Text(
                  'Est. ${topic.estimatedHours}h',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (topic.notes != null && topic.notes!.isNotEmpty) ...[
                  const SizedBox(width: 12),
                  const Icon(Icons.sticky_note_2_rounded,
                      size: 12, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      topic.notes!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
