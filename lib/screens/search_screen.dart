// Search & Filter Screen - search topics by name, filter by subject and status
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/topic_model.dart';
import '../providers/subject_provider.dart';
import '../services/app_theme.dart';
import '../widgets/common_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _filterSubjectId;
  TopicStatus? _filterStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Search & Filter'),
      ),
      body: Consumer<SubjectProvider>(
        builder: (context, provider, _) {
          // Apply search + filters
          final results = provider.topics.where((topic) {
            final matchesSearch = _searchQuery.isEmpty ||
                topic.name
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase());
            final matchesSubject = _filterSubjectId == null ||
                topic.subjectId == _filterSubjectId;
            final matchesStatus =
                _filterStatus == null || topic.status == _filterStatus;
            return matchesSearch && matchesSubject && matchesStatus;
          }).toList();

          return Column(
            children: [
              // ── Search Bar ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextField(
                  controller: _searchController,
                  autofocus: false,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search topics by name...',
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppTheme.primary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),
              ),

              // ── Filter Chips ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status filter
                    const Text(
                      'Filter by Status',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _filterStatusChip(null, 'All'),
                          _filterStatusChip(
                              TopicStatus.notStarted, 'Not Started'),
                          _filterStatusChip(
                              TopicStatus.inProgress, 'In Progress'),
                          _filterStatusChip(
                              TopicStatus.completed, 'Completed'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Subject filter
                    const Text(
                      'Filter by Subject',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _filterSubjectChip(null, 'All Subjects'),
                          ...provider.subjects.map(
                            (s) => _filterSubjectChip(s.id, s.name),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Results count ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    Text(
                      '${results.length} result${results.length != 1 ? 's' : ''} found',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (_searchQuery.isNotEmpty ||
                        _filterSubjectId != null ||
                        _filterStatus != null) ...[
                      const Spacer(),
                      TextButton(
                        onPressed: _clearFilters,
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const Divider(height: 1),

              // ── Results List ──
              Expanded(
                child: results.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.search_off_rounded,
                        title: 'No Topics Found',
                        subtitle: _searchQuery.isNotEmpty
                            ? 'Try a different search term or clear filters.'
                            : 'No topics match your selected filters.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final topic = results[index];
                          final subject = provider.subjects.firstWhere(
                            (s) => s.id == topic.subjectId,
                            orElse: () => provider.subjects.first,
                          );
                          return _SearchResultCard(
                            topic: topic,
                            subjectName: subject.name,
                            subjectColor: AppTheme.hexToColor(subject.colorHex),
                            searchQuery: _searchQuery,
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

  Widget _filterStatusChip(TopicStatus? status, String label) {
    final isSelected = _filterStatus == status;
    Color chipColor;
    if (status == null) {
      chipColor = AppTheme.primary;
    } else if (status == TopicStatus.notStarted) {
      chipColor = AppTheme.notStartedColor;
    } else if (status == TopicStatus.inProgress) {
      chipColor = AppTheme.inProgressColor;
    } else {
      chipColor = AppTheme.completedColor;
    }

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) =>
            setState(() => _filterStatus = isSelected ? null : status),
        backgroundColor: AppTheme.borderColor.withOpacity(0.4),
        selectedColor: chipColor.withOpacity(0.15),
        checkmarkColor: chipColor,
        labelStyle: TextStyle(
          color: isSelected ? chipColor : AppTheme.textSecondary,
          fontWeight:
              isSelected ? FontWeight.w600 : FontWeight.w400,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _filterSubjectChip(String? subjectId, String label) {
    final isSelected = _filterSubjectId == subjectId;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() =>
            _filterSubjectId = isSelected ? null : subjectId),
        backgroundColor: AppTheme.borderColor.withOpacity(0.4),
        selectedColor: AppTheme.primaryLight,
        checkmarkColor: AppTheme.primary,
        labelStyle: TextStyle(
          color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          fontSize: 12,
        ),
      ),
    );
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _filterSubjectId = null;
      _filterStatus = null;
    });
  }
}

// ─── Search Result Card ───────────────────────────────────────────────────────

class _SearchResultCard extends StatelessWidget {
  final TopicModel topic;
  final String subjectName;
  final Color subjectColor;
  final String searchQuery;

  const _SearchResultCard({
    required this.topic,
    required this.subjectName,
    required this.subjectColor,
    required this.searchQuery,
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
      child: Row(
        children: [
          Container(
            width: 4,
            height: 48,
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
                // Highlighted topic name
                _HighlightedText(
                  text: topic.name,
                  highlight: searchQuery,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subjectName,
                  style: TextStyle(
                    fontSize: 12,
                    color: subjectColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded,
                        size: 11, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${topic.estimatedHours}h estimated',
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
          StatusBadge(status: topic.status),
        ],
      ),
    );
  }
}

// ─── Highlighted Text ─────────────────────────────────────────────────────────

/// Highlights matching search query within text
class _HighlightedText extends StatelessWidget {
  final String text;
  final String highlight;
  final TextStyle style;

  const _HighlightedText({
    required this.text,
    required this.highlight,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (highlight.isEmpty) return Text(text, style: style);

    final lowerText = text.toLowerCase();
    final lowerHighlight = highlight.toLowerCase();
    final startIdx = lowerText.indexOf(lowerHighlight);

    if (startIdx == -1) return Text(text, style: style);

    final endIdx = startIdx + highlight.length;
    return RichText(
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, startIdx)),
          TextSpan(
            text: text.substring(startIdx, endIdx),
            style: style.copyWith(
              backgroundColor: AppTheme.primary.withOpacity(0.2),
              color: AppTheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          TextSpan(text: text.substring(endIdx)),
        ],
      ),
    );
  }
}
