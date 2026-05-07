// Dashboard Screen - shows overall study progress and smart suggestions
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/topic_model.dart';
import '../providers/schedule_provider.dart';
import '../providers/subject_provider.dart';
import '../services/app_theme.dart';
import '../services/user_service.dart'; // for personalised greeting
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<SubjectProvider, ScheduleProvider>(
      builder: (context, subjectProv, scheduleProv, _) {
        final totalSubjects = subjectProv.subjects.length;
        final totalTopics = subjectProv.totalTopics;
        final completed = subjectProv.completedTopics;
        final inProgress = subjectProv.inProgressTopics;
        final pending = subjectProv.pendingTopics;
        final overallPct = subjectProv.overallCompletion;
        final todaySessions = scheduleProv.todaySchedules;
        final suggestion = subjectProv.leastCompletedSubject;

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: CustomScrollView(
            slivers: [
              // ─── App Bar ────────────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 160,
                floating: false,
                pinned: true,
                backgroundColor: AppTheme.surface,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppTheme.primary, Color(0xFF9C8DFF)],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.school_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // ── Personalised greeting (NEW) ──
                                    Text(
                                      _buildGreeting(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      _getGreeting(),
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.85),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Overall progress bar
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Overall Progress: ${(overallPct * 100).toInt()}%',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        child: LinearProgressIndicator(
                                          value: overallPct,
                                          minHeight: 8,
                                          backgroundColor:
                                              Colors.white.withOpacity(0.3),
                                          valueColor:
                                              const AlwaysStoppedAnimation<
                                                  Color>(Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                title: const Text('Dashboard'),
                titleTextStyle: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),

              // ─── Content ─────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Stat Cards Grid ──
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.1,
                        children: [
                          StatCard(
                            label: 'Subjects',
                            value: '$totalSubjects',
                            icon: Icons.menu_book_rounded,
                            color: AppTheme.primary,
                          ),
                          StatCard(
                            label: 'Total Topics',
                            value: '$totalTopics',
                            icon: Icons.topic_rounded,
                            color: AppTheme.info,
                          ),
                          StatCard(
                            label: 'Completed',
                            value: '$completed',
                            icon: Icons.check_circle_rounded,
                            color: AppTheme.success,
                          ),
                          StatCard(
                            label: 'Pending',
                            value: '$pending',
                            icon: Icons.pending_actions_rounded,
                            color: AppTheme.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ── Smart Suggestion Card ──
                      if (suggestion != null) ...[
                        _SuggestionCard(
                          subjectName: suggestion.name,
                          completion: subjectProv
                              .completionForSubject(suggestion.id),
                          nextTopic: subjectProv.suggestedNextTopic?.name,
                        ),
                        const SizedBox(height: 20),
                      ],

                      // ── Pie Chart: Topic Status Distribution ──
                      if (totalTopics > 0) ...[
                        const SectionHeader(title: 'Study Progress Overview'),
                        const SizedBox(height: 12),
                        _StatusPieChart(
                          notStarted: pending,
                          inProgress: inProgress,
                          completed: completed,
                        ),
                        const SizedBox(height: 20),
                      ],

                      // ── Subject Progress Bars ──
                      if (subjectProv.subjects.isNotEmpty) ...[
                        const SectionHeader(title: 'Subject Completion'),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.borderColor),
                          ),
                          child: Column(
                            children: subjectProv.subjects.map((subject) {
                              final pct = subjectProv
                                  .completionForSubject(subject.id);
                              final color = AppTheme.hexToColor(subject.colorHex);
                              final topicCount = subjectProv
                                  .getTopicsForSubject(subject.id)
                                  .length;
                              final completedCount = subjectProv
                                  .getTopicsForSubject(subject.id)
                                  .where((t) =>
                                      t.status == TopicStatus.completed)
                                  .length;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: LabeledProgressBar(
                                  label: subject.name,
                                  progress: pct,
                                  color: color,
                                  trailing:
                                      '$completedCount/$topicCount topics',
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // ── Today's Sessions ──
                      const SectionHeader(title: "Today's Sessions"),
                      const SizedBox(height: 12),
                      if (todaySessions.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.borderColor),
                          ),
                          child: const Center(
                            child: Text(
                              'No sessions scheduled for today',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        )
                      else
                        ...todaySessions.map((s) => _TodaySessionTile(
                              session: s,
                            )),

                      // Motivational quote
                      const SizedBox(height: 20),
                      _MotivationalQuote(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Builds a personalised greeting using the saved username.
  /// Falls back to the app name if no username is stored yet.
  String _buildGreeting() {
    final name = UserService.getUsername();
    if (name == null || name.isEmpty) return 'Smart Study Planner';
    return 'Welcome, $name 👋';
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning! Ready to study? 🌅';
    if (hour < 17) return 'Good afternoon! Keep it up! ☀️';
    return 'Good evening! Stay focused! 🌙';
  }
}

// ─── Smart Suggestion Card ────────────────────────────────────────────────────

class _SuggestionCard extends StatelessWidget {
  final String subjectName;
  final double completion;
  final String? nextTopic;

  const _SuggestionCard({
    required this.subjectName,
    required this.completion,
    this.nextTopic,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF3CD), Color(0xFFFFE699)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD60A).withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: Color(0xFFF59E0B),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Smart Suggestion',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFB45309),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Focus more on $subjectName',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF78350F),
                  ),
                ),
                if (nextTopic != null)
                  Text(
                    'Next: $nextTopic',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF92400E),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  '${(completion * 100).toInt()}% completed',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFB45309),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Status Pie Chart ─────────────────────────────────────────────────────────

class _StatusPieChart extends StatefulWidget {
  final int notStarted;
  final int inProgress;
  final int completed;

  const _StatusPieChart({
    required this.notStarted,
    required this.inProgress,
    required this.completed,
  });

  @override
  State<_StatusPieChart> createState() => _StatusPieChartState();
}

class _StatusPieChartState extends State<_StatusPieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final total = widget.notStarted + widget.inProgress + widget.completed;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          // Pie chart
          SizedBox(
            height: 160,
            width: 160,
            child: PieChart(
              PieChartData(
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          response == null ||
                          response.touchedSection == null) {
                        _touchedIndex = -1;
                        return;
                      }
                      _touchedIndex =
                          response.touchedSection!.touchedSectionIndex;
                    });
                  },
                ),
                sectionsSpace: 3,
                centerSpaceRadius: 40,
                sections: [
                  if (widget.notStarted > 0)
                    PieChartSectionData(
                      color: AppTheme.notStartedColor,
                      value: widget.notStarted.toDouble(),
                      title: _touchedIndex == 0
                          ? '${widget.notStarted}'
                          : '',
                      radius: _touchedIndex == 0 ? 55 : 50,
                      titleStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  if (widget.inProgress > 0)
                    PieChartSectionData(
                      color: AppTheme.inProgressColor,
                      value: widget.inProgress.toDouble(),
                      title: _touchedIndex == 1
                          ? '${widget.inProgress}'
                          : '',
                      radius: _touchedIndex == 1 ? 55 : 50,
                      titleStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  if (widget.completed > 0)
                    PieChartSectionData(
                      color: AppTheme.completedColor,
                      value: widget.completed.toDouble(),
                      title: _touchedIndex == 2
                          ? '${widget.completed}'
                          : '',
                      radius: _touchedIndex == 2 ? 55 : 50,
                      titleStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          // Legend
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LegendItem(
                  color: AppTheme.notStartedColor,
                  label: 'Not Started',
                  count: widget.notStarted,
                  total: total,
                ),
                const SizedBox(height: 12),
                _LegendItem(
                  color: AppTheme.inProgressColor,
                  label: 'In Progress',
                  count: widget.inProgress,
                  total: total,
                ),
                const SizedBox(height: 12),
                _LegendItem(
                  color: AppTheme.completedColor,
                  label: 'Completed',
                  count: widget.completed,
                  total: total,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int count;
  final int total;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.count,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (count / total * 100).toInt() : 0;
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                '$count topics • $pct%',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Today Session Tile ───────────────────────────────────────────────────────

class _TodaySessionTile extends StatelessWidget {
  final dynamic session;

  const _TodaySessionTile({required this.session});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.schedule_rounded,
                color: AppTheme.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.topicName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${session.subjectName} • ${session.scheduledTime} • ${session.durationHours}h',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (session.isCompleted)
            const Icon(Icons.check_circle_rounded,
                color: AppTheme.completedColor, size: 20),
        ],
      ),
    );
  }
}

// ─── Motivational Quote ───────────────────────────────────────────────────────

class _MotivationalQuote extends StatelessWidget {
  final List<String> _quotes = const [
    '"The secret of getting ahead is getting started." – Mark Twain',
    '"Study hard, for the well is deep, and our brains are shallow." – Richard Baxter',
    '"An investment in knowledge pays the best interest." – Benjamin Franklin',
    '"Education is the passport to the future." – Malcolm X',
    '"The more that you read, the more things you will know." – Dr. Seuss',
  ];

  _MotivationalQuote();

  @override
  Widget build(BuildContext context) {
    final quoteIndex = DateTime.now().day % _quotes.length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEEEDFF), Color(0xFFE0DEFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.format_quote_rounded,
              color: AppTheme.primary, size: 28),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _quotes[quoteIndex],
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF4B48A5),
                fontStyle: FontStyle.italic,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
