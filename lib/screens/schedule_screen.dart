// Study Scheduling Screen - create and view study sessions
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/subject_provider.dart';
import '../services/app_theme.dart';
import '../widgets/common_widgets.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Study Schedule'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primary,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'All Sessions'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _UpcomingTab(),
          _AllSessionsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddScheduleBottomSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Schedule Session'),
      ),
    );
  }

  void _showAddScheduleBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddScheduleSheet(),
    );
  }
}

// ─── Upcoming Tab ─────────────────────────────────────────────────────────────

class _UpcomingTab extends StatelessWidget {
  const _UpcomingTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<ScheduleProvider>(
      builder: (context, provider, _) {
        final upcoming = provider.upcomingSchedules;
        if (upcoming.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.event_note_rounded,
            title: 'No Upcoming Sessions',
            subtitle:
                'Tap the button below to schedule your first study session.',
          );
        }
        // Group by date
        final grouped = <String, List<dynamic>>{};
        for (final s in upcoming) {
          final key = DateFormat('MMM dd, yyyy').format(s.scheduledDate);
          grouped[key] = [...(grouped[key] ?? []), s];
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: grouped.length,
          itemBuilder: (context, index) {
            final date = grouped.keys.elementAt(index);
            final sessions = grouped[date]!;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, top: 8),
                  child: Text(
                    date,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
                ...sessions.map((s) => _SessionCard(session: s)),
                const SizedBox(height: 8),
              ],
            );
          },
        );
      },
    );
  }
}

// ─── All Sessions Tab ─────────────────────────────────────────────────────────

class _AllSessionsTab extends StatelessWidget {
  const _AllSessionsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<ScheduleProvider>(
      builder: (context, provider, _) {
        final sessions = provider.schedules;
        if (sessions.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.calendar_today_rounded,
            title: 'No Sessions Yet',
            subtitle: 'Your scheduled study sessions will appear here.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: sessions.length,
          itemBuilder: (context, i) => _SessionCard(session: sessions[i]),
        );
      },
    );
  }
}

// ─── Session Card ─────────────────────────────────────────────────────────────

class _SessionCard extends StatelessWidget {
  final dynamic session;

  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: session.isCompleted
            ? AppTheme.completedColor.withOpacity(0.05)
            : AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: session.isCompleted
              ? AppTheme.completedColor.withOpacity(0.3)
              : AppTheme.borderColor,
        ),
      ),
      child: Row(
        children: [
          // Time column
          Column(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      session.scheduledTime.split(':')[0],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                    Text(
                      session.scheduledTime.contains('AM') ? 'AM' : 'PM',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.topicName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    decoration: session.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                    decorationColor: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  session.subjectName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 12, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('MMM dd').format(session.scheduledDate),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(Icons.timer_outlined,
                        size: 12, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${session.durationHours}h',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Actions
          Column(
            children: [
              GestureDetector(
                onTap: () {
                  context
                      .read<ScheduleProvider>()
                      .toggleComplete(session.id);
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: session.isCompleted
                        ? AppTheme.completedColor.withOpacity(0.15)
                        : AppTheme.borderColor.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    session.isCompleted
                        ? Icons.check_rounded
                        : Icons.check_rounded,
                    color: session.isCompleted
                        ? AppTheme.completedColor
                        : AppTheme.textSecondary,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () async {
                  final confirmed =
                      await showDeleteConfirmDialog(context, session.topicName);
                  if (confirmed == true && context.mounted) {
                    await context
                        .read<ScheduleProvider>()
                        .deleteSchedule(session.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Session deleted')),
                      );
                    }
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.danger.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppTheme.danger,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Add Schedule Bottom Sheet ────────────────────────────────────────────────

class _AddScheduleSheet extends StatefulWidget {
  const _AddScheduleSheet();

  @override
  State<_AddScheduleSheet> createState() => _AddScheduleSheetState();
}

class _AddScheduleSheetState extends State<_AddScheduleSheet> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedSubjectId;
  String? _selectedTopicId;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  final _durationController = TextEditingController(text: '1.0');
  bool _isSaving = false;

  @override
  void dispose() {
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subjectProvider = context.watch<SubjectProvider>();
    final subjects = subjectProvider.subjects;

    final topics = _selectedSubjectId != null
        ? subjectProvider.getTopicsForSubject(_selectedSubjectId!)
        : [];

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.borderColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Schedule Study Session',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 20),

              // Subject dropdown
              DropdownButtonFormField<String>(
                value: _selectedSubjectId,
                decoration: const InputDecoration(
                  labelText: 'Select Subject *',
                  prefixIcon: Icon(Icons.menu_book_rounded),
                ),
                hint: const Text('Choose subject'),
                items: subjects
                    .map((s) => DropdownMenuItem(
                          value: s.id,
                          child: Text(s.name),
                        ))
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedSubjectId = v;
                    _selectedTopicId = null;
                  });
                },
                validator: (v) =>
                    v == null ? 'Please select a subject' : null,
              ),
              const SizedBox(height: 12),

              // Topic dropdown
              DropdownButtonFormField<String>(
                value: _selectedTopicId,
                decoration: const InputDecoration(
                  labelText: 'Select Topic *',
                  prefixIcon: Icon(Icons.topic_rounded),
                ),
                hint: const Text('Choose topic'),
                items: topics
                    .map<DropdownMenuItem<String>>((t) => DropdownMenuItem<String>(
                          value: t.id as String,
                          child: Text(t.name as String),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedTopicId = v),
                validator: (v) =>
                    v == null ? 'Please select a topic' : null,
              ),
              const SizedBox(height: 12),

              // Date picker
              GestureDetector(
                onTap: _pickDate,
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: TextEditingController(
                      text: DateFormat('MMM dd, yyyy').format(_selectedDate),
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Date *',
                      prefixIcon: Icon(Icons.calendar_today_rounded),
                      suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Time picker
              GestureDetector(
                onTap: _pickTime,
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: TextEditingController(
                      text: _selectedTime.format(context),
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Time *',
                      prefixIcon: Icon(Icons.access_time_rounded),
                      suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Duration
              TextFormField(
                controller: _durationController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Duration (hours) *',
                  prefixIcon: Icon(Icons.timer_outlined),
                  suffixText: 'hrs',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final val = double.tryParse(v);
                  if (val == null || val <= 0) return 'Enter a valid duration';
                  return null;
                },
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveSchedule,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Session'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _saveSchedule() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final subjectProvider = context.read<SubjectProvider>();
    final subject =
        subjectProvider.subjects.firstWhere((s) => s.id == _selectedSubjectId);
    final topic = subjectProvider
        .getTopicsForSubject(_selectedSubjectId!)
        .firstWhere((t) => t.id == _selectedTopicId);

    await context.read<ScheduleProvider>().addSchedule(
          subjectId: subject.id,
          subjectName: subject.name,
          topicId: topic.id,
          topicName: topic.name,
          date: _selectedDate,
          time: _selectedTime.format(context),
          duration: double.parse(_durationController.text.trim()),
        );

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session scheduled successfully!')),
      );
    }
  }
}
