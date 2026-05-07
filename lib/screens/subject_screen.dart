// Subject & Topic Management Screen
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/topic_model.dart';
import '../providers/subject_provider.dart';
import '../services/app_theme.dart';
import '../widgets/common_widgets.dart';

class SubjectScreen extends StatefulWidget {
  const SubjectScreen({super.key});

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  // Currently expanded subject (shows its topics)
  String? _expandedSubjectId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Subjects & Topics'),
        actions: [
          IconButton(
            tooltip: 'Add Subject',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddSubjectDialog(context),
          ),
        ],
      ),
      body: Consumer<SubjectProvider>(
        builder: (context, provider, _) {
          if (provider.subjects.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.menu_book_rounded,
              title: 'No Subjects Yet',
              subtitle: 'Add your first subject to start organizing your study plan.',
              actionLabel: 'Add Subject',
              onAction: () => _showAddSubjectDialog(context),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.subjects.length,
            itemBuilder: (context, index) {
              final subject = provider.subjects[index];
              final topics = provider.getTopicsForSubject(subject.id);
              final completion = provider.completionForSubject(subject.id);
              final isExpanded = _expandedSubjectId == subject.id;
              final subjectColor = AppTheme.hexToColor(subject.colorHex);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: subjectColor.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // ── Subject Header ──
                      InkWell(
                        onTap: () {
                          setState(() {
                            _expandedSubjectId =
                                isExpanded ? null : subject.id;
                          });
                        },
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  // Color indicator
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: subjectColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.menu_book_rounded,
                                      color: subjectColor,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          subject.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          '${topics.length} topics • ${(completion * 100).toInt()}% done',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Actions
                                  _SubjectActionMenu(
                                    onEdit: () => _showEditSubjectDialog(
                                        context, subject.id, subject.name),
                                    onDelete: () async {
                                      final confirmed =
                                          await showDeleteConfirmDialog(
                                              context, subject.name);
                                      if (confirmed == true && context.mounted) {
                                        await context
                                            .read<SubjectProvider>()
                                            .deleteSubject(subject.id);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                                content:
                                                    Text('Subject deleted')),
                                          );
                                        }
                                      }
                                    },
                                    onAddTopic: () => _showAddTopicDialog(
                                        context, subject.id),
                                  ),
                                  Icon(
                                    isExpanded
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
                                    color: AppTheme.textSecondary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Progress bar
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: completion,
                                  minHeight: 6,
                                  backgroundColor:
                                      subjectColor.withOpacity(0.12),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      subjectColor),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // ── Topics List (expanded) ──
                      if (isExpanded) ...[
                        const Divider(height: 1),
                        if (topics.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                const Text(
                                  'No topics yet. Add your first topic!',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ElevatedButton.icon(
                                  onPressed: () => _showAddTopicDialog(
                                      context, subject.id),
                                  icon: const Icon(Icons.add_rounded, size: 16),
                                  label: const Text('Add Topic'),
                                ),
                              ],
                            ),
                          )
                        else
                          ...topics.asMap().entries.map((entry) {
                            final topic = entry.value;
                            final isLast =
                                entry.key == topics.length - 1;
                            return _TopicTile(
                              topic: topic,
                              subjectColor: subjectColor,
                              isLast: isLast,
                              onEdit: () =>
                                  _showEditTopicDialog(context, topic),
                              onDelete: () async {
                                final confirmed =
                                    await showDeleteConfirmDialog(
                                        context, topic.name);
                                if (confirmed == true && context.mounted) {
                                  await context
                                      .read<SubjectProvider>()
                                      .deleteTopic(topic.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text('Topic deleted')),
                                    );
                                  }
                                }
                              },
                            );
                          }),
                        // Add topic button at bottom
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                          child: TextButton.icon(
                            onPressed: () =>
                                _showAddTopicDialog(context, subject.id),
                            icon: Icon(Icons.add_rounded,
                                color: subjectColor, size: 16),
                            label: Text(
                              'Add Topic',
                              style: TextStyle(color: subjectColor),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSubjectDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Subject'),
      ),
    );
  }

  // ─── Add Subject Dialog ─────────────────────────────────────────────────────
  void _showAddSubjectDialog(BuildContext context) {
    final nameController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Add Subject'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: nameController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Subject Name',
              hintText: 'e.g. Mathematics, DBMS...',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Name is required' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await context
                    .read<SubjectProvider>()
                    .addSubject(nameController.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Subject added!')),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  // ─── Edit Subject Dialog ────────────────────────────────────────────────────
  void _showEditSubjectDialog(
      BuildContext context, String id, String currentName) {
    final nameController = TextEditingController(text: currentName);
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Subject'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: nameController,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Subject Name'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Name is required' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await context
                    .read<SubjectProvider>()
                    .updateSubject(id, nameController.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ─── Add Topic Dialog ───────────────────────────────────────────────────────
  void _showAddTopicDialog(BuildContext context, String subjectId) {
    final nameController = TextEditingController();
    final hoursController = TextEditingController(text: '1.0');
    final notesController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Add Topic'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Topic Name',
                    hintText: 'e.g. Normalization, Binary Trees...',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Name is required'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: hoursController,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Estimated Hours',
                    hintText: 'e.g. 2.5',
                    suffixText: 'hrs',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    if (double.tryParse(v) == null) return 'Enter a valid number';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'Additional notes...',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await context.read<SubjectProvider>().addTopic(
                      subjectId: subjectId,
                      name: nameController.text.trim(),
                      estimatedHours:
                          double.parse(hoursController.text.trim()),
                      notes: notesController.text.trim().isEmpty
                          ? null
                          : notesController.text.trim(),
                    );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Topic added!')),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  // ─── Edit Topic Dialog ──────────────────────────────────────────────────────
  void _showEditTopicDialog(BuildContext context, TopicModel topic) {
    final nameController = TextEditingController(text: topic.name);
    final hoursController =
        TextEditingController(text: '${topic.estimatedHours}');
    final notesController = TextEditingController(text: topic.notes ?? '');
    TopicStatus selectedStatus = topic.status;
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: const Text('Edit Topic'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration:
                        const InputDecoration(labelText: 'Topic Name'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: hoursController,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Estimated Hours',
                      suffixText: 'hrs',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      if (double.tryParse(v) == null) {
                        return 'Enter a valid number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<TopicStatus>(
                    value: selectedStatus,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: TopicStatus.values.map((s) {
                      return DropdownMenuItem(
                        value: s,
                        child: Text(_statusLabel(s)),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setDialogState(() => selectedStatus = v);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final updated = TopicModel(
                    id: topic.id,
                    subjectId: topic.subjectId,
                    name: nameController.text.trim(),
                    estimatedHours:
                        double.parse(hoursController.text.trim()),
                    status: selectedStatus,
                    createdAt: topic.createdAt,
                    notes: notesController.text.trim().isEmpty
                        ? null
                        : notesController.text.trim(),
                  );
                  await context
                      .read<SubjectProvider>()
                      .updateTopic(updated);
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(TopicStatus status) {
    switch (status) {
      case TopicStatus.notStarted:
        return 'Not Started';
      case TopicStatus.inProgress:
        return 'In Progress';
      case TopicStatus.completed:
        return 'Completed';
    }
  }
}

// ─── Subject Action Menu ──────────────────────────────────────────────────────

class _SubjectActionMenu extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAddTopic;

  const _SubjectActionMenu({
    required this.onEdit,
    required this.onDelete,
    required this.onAddTopic,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded,
          color: AppTheme.textSecondary),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (value) {
        if (value == 'edit') onEdit();
        if (value == 'delete') onDelete();
        if (value == 'add_topic') onAddTopic();
      },
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'add_topic',
          child: Row(children: [
            Icon(Icons.add_rounded, size: 18, color: AppTheme.primary),
            SizedBox(width: 8),
            Text('Add Topic'),
          ]),
        ),
        const PopupMenuItem(
          value: 'edit',
          child: Row(children: [
            Icon(Icons.edit_rounded, size: 18, color: AppTheme.textSecondary),
            SizedBox(width: 8),
            Text('Edit'),
          ]),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(children: [
            Icon(Icons.delete_outline_rounded, size: 18, color: AppTheme.danger),
            SizedBox(width: 8),
            Text('Delete', style: TextStyle(color: AppTheme.danger)),
          ]),
        ),
      ],
    );
  }
}

// ─── Topic Tile ───────────────────────────────────────────────────────────────

class _TopicTile extends StatelessWidget {
  final TopicModel topic;
  final Color subjectColor;
  final bool isLast;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TopicTile({
    required this.topic,
    required this.subjectColor,
    required this.isLast,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: subjectColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded,
                            size: 12, color: AppTheme.textSecondary),
                        const SizedBox(width: 3),
                        Text(
                          '${topic.estimatedHours}h',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        if (topic.notes != null &&
                            topic.notes!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.note_rounded,
                              size: 12, color: AppTheme.textSecondary),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              StatusBadge(status: topic.status),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded,
                    color: AppTheme.textSecondary, size: 20),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                onSelected: (v) {
                  if (v == 'edit') onEdit();
                  if (v == 'delete') onDelete();
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(children: [
                      Icon(Icons.edit_rounded,
                          size: 18, color: AppTheme.textSecondary),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ]),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 18, color: AppTheme.danger),
                      SizedBox(width: 8),
                      Text('Delete',
                          style: TextStyle(color: AppTheme.danger)),
                    ]),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!isLast)
          const Divider(height: 1, indent: 32, endIndent: 16),
      ],
    );
  }
}
