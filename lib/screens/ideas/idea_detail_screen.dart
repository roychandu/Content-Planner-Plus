import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../common_widgets/app_colors.dart';
import '../../common_widgets/app_text_styles.dart';
import 'package:intl/intl.dart';
import '../../services/idea_service.dart';
import '../../models/idea_model.dart';
import '../../services/notification_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'performance_insights.dart';
import 'reuse_idea_screen.dart';

class IdeaDetailScreen extends StatefulWidget {
  final String ideaId;
  final bool showReuseButton;

  const IdeaDetailScreen({
    super.key,
    required this.ideaId,
    this.showReuseButton = true,
  });

  @override
  State<IdeaDetailScreen> createState() => _IdeaDetailScreenState();
}

class _IdeaDetailScreenState extends State<IdeaDetailScreen> {
  final IdeaService _ideaService = IdeaService();
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Periodically refresh the UI so "Mark as Posted" appears immediately
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Idea Details',
          style: AppTextStyles.h5.copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: StreamBuilder<List<Idea>>(
        stream: _ideaService.getIdeasStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final ideas = snapshot.data ?? [];
          final ideaIndex = ideas.indexWhere((i) => i.id == widget.ideaId);
          if (ideaIndex == -1) {
            return const Center(child: Text('Idea not found'));
          }
          final idea = ideas[ideaIndex];

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIdeaSection(idea),
                const SizedBox(height: 16),
                _buildActionButtons(context, idea),
                if (idea.status == IdeaStatus.posted) ...[
                  const SizedBox(height: 24),
                  PerformanceInsights(ideas: [idea]),
                ],
                const SizedBox(height: 16),
                Divider(color: AppColors.border.withOpacity(0.5)),
                const SizedBox(height: 24),
                _buildReusedHistorySection(context, idea, ideas),
                const SizedBox(height: 16),
                Divider(color: AppColors.border.withOpacity(0.5)),
                const SizedBox(height: 24),
                _buildChecklistSection(idea),
                const SizedBox(height: 16),
                Divider(color: AppColors.border),
                const SizedBox(height: 24),
                _buildHistorySection(idea),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildChecklistSection(Idea idea) {
    if (idea.checklist.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Checklist',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${idea.checklist.where((e) => e.isDone).length}/${idea.checklist.length} DONE',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textTertiary,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...idea.checklist.map(
          (item) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: AppColors.cardBackground.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border.withOpacity(0.3)),
            ),
            child: ListTile(
              dense: true,
              onTap: () async {
                final newChecklist = List<ChecklistItem>.from(idea.checklist);
                final index = newChecklist.indexOf(item);
                newChecklist[index] = ChecklistItem(
                  title: item.title,
                  isDone: !item.isDone,
                );
                await _ideaService.saveIdea(
                  idea.copyWith(
                    checklist: newChecklist,
                    updatedAt: DateTime.now(),
                  ),
                );
              },
              leading: Icon(
                item.isDone
                    ? CupertinoIcons.checkmark_circle_fill
                    : CupertinoIcons.circle,
                color: item.isDone ? AppColors.success : AppColors.textTertiary,
                size: 20,
              ),
              title: Text(
                item.title,
                style: TextStyle(
                  color: item.isDone
                      ? AppColors.textTertiary.withOpacity(0.6)
                      : AppColors.textPrimary,
                  decoration: item.isDone ? TextDecoration.lineThrough : null,
                  decorationColor: AppColors.textTertiary,
                  decorationThickness: 2.0,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIdeaSection(Idea idea) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (idea.thumbnailUrl != null && idea.thumbnailUrl!.isNotEmpty) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              idea.thumbnailUrl!,
              width: double.infinity,
              fit: BoxFit.fitWidth,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.broken_image,
                    color: AppColors.textTertiary,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
        if (idea.title.isNotEmpty)
          Text(
            idea.title,
            style: AppTextStyles.h4.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        if (idea.title.isNotEmpty) const SizedBox(height: 12),
        Text(
          idea.text,
          style: AppTextStyles.h6.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            if (idea.platform != null)
              _buildTag(idea.platform!, AppColors.primary),
            if (idea.platform != null) const SizedBox(width: 8),
            if (idea.contentType != null)
              _buildTag(idea.contentType!, AppColors.success),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildStatusBadge(idea.status),
                if (idea.status == IdeaStatus.planned &&
                    idea.plannedDetails != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        CupertinoIcons.calendar,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat(
                          'MMM dd, HH:mm',
                        ).format(idea.plannedDetails!.scheduleDate),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
        if (idea.tags.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: idea.tags
                .map((tag) => _buildTag('#$tag', AppColors.textTertiary))
                .toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, Idea idea) {
    bool canMarkAsPosted = false;
    if (idea.status == IdeaStatus.planned && idea.plannedDetails != null) {
      if (!DateTime.now().isBefore(idea.plannedDetails!.scheduleDate)) {
        canMarkAsPosted = true;
      }
    }

    return Column(
      children: [
        if (idea.status != IdeaStatus.posted) ...[
          _buildActionButton(
            label: idea.status == IdeaStatus.planned
                ? 'Reschedule Content'
                : 'Schedule Content',
            icon: CupertinoIcons.calendar,
            gradient: AppColors.cat2Gradient,
            onTap: () async {
              final now = DateTime.now();
              final firstDate = DateTime(now.year, now.month, now.day);

              DateTime initialDate = idea.plannedDetails?.scheduleDate ?? now;
              if (initialDate.isBefore(firstDate)) {
                initialDate = now;
              }

              final date = await showDatePicker(
                context: context,
                initialDate: initialDate,
                firstDate: firstDate,
                lastDate: now.add(const Duration(days: 365)),
              );
              if (date != null && context.mounted) {
                final time = await showTimePicker(
                  context: context,
                  initialTime: idea.plannedDetails != null
                      ? TimeOfDay.fromDateTime(
                          idea.plannedDetails!.scheduleDate,
                        )
                      : TimeOfDay.now(),
                );

                if (time != null && context.mounted) {
                  final DateTime scheduleDateTime = DateTime(
                    date.year,
                    date.month,
                    date.day,
                    time.hour,
                    time.minute,
                  );

                  final updatedIdea = idea.copyWith(
                    status: IdeaStatus.planned,
                    updatedAt: DateTime.now(),
                    plannedDetails: PlannedDetails(
                      scheduleDate: scheduleDateTime,
                      scheduleTime:
                          "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}",
                    ),
                  );

                  await _ideaService.saveIdea(updatedIdea);

                  // Schedule Local Notification
                  await NotificationService.scheduleIdeaReminder(updatedIdea);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Scheduled for ${DateFormat('MMM dd, HH:mm').format(scheduleDateTime)}! Reminder set.',
                        ),
                      ),
                    );
                  }
                }
              }
            },
          ),
          const SizedBox(height: 12),
          if (canMarkAsPosted)
            _buildActionButton(
              label: 'Mark as Posted',
              icon: CupertinoIcons.check_mark_circled,
              gradient: AppColors.cat2Gradient,
              gradientBorderAndText: false,
              onTap: () async {
                await _ideaService.saveIdea(
                  idea.copyWith(
                    status: IdeaStatus.posted,
                    updatedAt: DateTime.now(),
                  ),
                );
                await NotificationService.cancelReminder(idea.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Marked as posted!')),
                  );
                }
              },
            ),
          if (canMarkAsPosted) const SizedBox(height: 12),
        ],
        if (widget.showReuseButton) ...[
          _buildActionButton(
            label: 'Reuse This Idea',
            icon: CupertinoIcons.refresh,
            color: AppColors.accent1,
            isSpecial: true,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ReuseIdeaScreen(originalIdea: idea),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (idea.status == IdeaStatus.posted)
          _buildActionButton(
            label: 'Update Performance',
            icon: CupertinoIcons.graph_square,
            color: AppColors.success,
            onTap: () => _showMetricsUpdate(context, idea),
          ),
        if (idea.postUrl != null && idea.postUrl!.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildActionButton(
            label: 'Open Post',
            icon: CupertinoIcons.link,
            color: AppColors.textPrimary,
            onTap: () async {
              final uri = Uri.parse(idea.postUrl!);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            },
          ),
        ],
      ],
    );
  }

  Widget _buildReusedHistorySection(
    BuildContext context,
    Idea idea,
    List<Idea> allIdeas,
  ) {
    final rootId = idea.originalIdeaId ?? idea.id;
    final historySteps = allIdeas
        .where((i) => i.id == rootId || i.originalIdeaId == rootId)
        .toList();

    // Sort by date created desc (newest first)
    historySteps.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (historySteps.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reuse History',
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        ...historySteps.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          final isLast = idx == historySteps.length - 1;

          String title = item.id == rootId
              ? 'First Draft Created'
              : 'Used on ${item.platform ?? "Platform"}';
          String subtitle = DateFormat(
            'MMM d, yyyy • hh:mm a',
          ).format(item.createdAt);

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: 8),
                Column(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.border.withOpacity(0.5),
                        ),
                      ),
                      child: const Icon(
                        CupertinoIcons.arrow_2_circlepath,
                        size: 14,
                        color: AppColors.success,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: AppColors.border.withOpacity(0.2),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(bottom: isLast ? 0 : 20),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.border.withOpacity(AppColors.isDark ? 0.3 : 0.8),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withOpacity(AppColors.isDark ? 0.2 : 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textTertiary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    Color? color,
    List<Color>? gradient,
    bool gradientBorderAndText = false,
    required VoidCallback onTap,
    bool isSpecial = false,
  }) {
    bool isPressed = false;
    final bool hasGradient = gradient != null;
    final bool useGradientBorder = hasGradient && gradientBorderAndText;
    final Color effectiveColor = useGradientBorder
        ? AppColors.textPrimary
        : (hasGradient
              ? (AppColors.isDark ? AppColors.black : AppColors.white)
              : color!);

    return StatefulBuilder(
      builder: (context, setState) {
        Widget content = Row(
          children: [
            Icon(icon, color: effectiveColor, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: effectiveColor,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const Spacer(),
            Icon(
              isPressed ? Icons.arrow_forward : Icons.chevron_right,
              color: effectiveColor,
              size: 20,
            ),
          ],
        );

        if (useGradientBorder) {
          content = ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: gradient,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ).createShader(Offset.zero & bounds.size),
            child: content,
          );
        }

        return InkWell(
          onTap: onTap,
          onHighlightChanged: (highlight) {
            setState(() => isPressed = highlight);
          },
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              gradient: hasGradient
                  ? LinearGradient(
                      colors: gradient,
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : null,
              borderRadius: BorderRadius.circular(8),
              boxShadow: (hasGradient || isSpecial || isPressed)
                  ? [
                      BoxShadow(
                        color: (hasGradient ? gradient.first : color!)
                            .withOpacity(isPressed ? 0.3 : 0.1),
                        blurRadius: isPressed ? 12 : 8,
                        spreadRadius: isPressed ? 2 : 0,
                      ),
                    ]
                  : null,
            ),
            child: Container(
              margin: useGradientBorder
                  ? const EdgeInsets.all(1.5)
                  : EdgeInsets.zero,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: useGradientBorder
                    ? AppColors.background
                    : (hasGradient
                          ? Colors.transparent
                          : (isPressed
                                ? color!.withOpacity(0.2)
                                : (isSpecial
                                      ? color!.withOpacity(0.15)
                                      : color!.withOpacity(0.1)))),
                borderRadius: useGradientBorder
                    ? BorderRadius.circular(8)
                    : BorderRadius.circular(8),
                border: hasGradient
                    ? null
                    : Border.all(
                        color: isPressed ? color! : color!.withOpacity(0.3),
                        width: isPressed ? 1.5 : 1,
                      ),
              ),
              child: content,
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistorySection(Idea idea) {
    if (idea.metricsHistory == null || idea.metricsHistory!.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance History',
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...idea.metricsHistory!.reversed.map(
          (m) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${m.updatedAt.day}/${m.updatedAt.month}',
                  style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
                ),
                Text(
                  '${m.likes} Likes',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
                ),
                Text(
                  '${m.comments} Comments',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
                ),
                Text(
                  '${_formatCount(m.views.toDouble())} Views',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatCount(double value) {
    if (value >= 1000000) {
      double m = value / 1000000;
      return '${m.toStringAsFixed(m % 1 == 0 ? 0 : 1)}m';
    } else if (value >= 1000) {
      double k = value / 1000;
      return '${k.toStringAsFixed(k % 1 == 0 ? 0 : 1)}k';
    } else {
      return value.toInt().toString();
    }
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(IdeaStatus status) {
    Color color;
    String label;
    switch (status) {
      case IdeaStatus.unplanned:
        color = AppColors.textTertiary;
        label = 'Unplanned';
        break;
      case IdeaStatus.planned:
        color = AppColors.warning;
        label = 'Planned';
        break;
      case IdeaStatus.posted:
        color = AppColors.success;
        label = 'Posted';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showMetricsUpdate(BuildContext context, Idea idea) {
    final likesController = TextEditingController();
    final commentsController = TextEditingController();
    final viewsController = TextEditingController();
    final postUrlController = TextEditingController(text: idea.postUrl);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, controller) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              controller: controller,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Performance Update',
                          style: AppTextStyles.h6.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            CupertinoIcons.xmark,
                            color: AppColors.textTertiary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Update metrics when numbers settle.',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildMetricField('Likes', likesController),
                    const SizedBox(height: 16),
                    _buildMetricField('Comments', commentsController),
                    const SizedBox(height: 16),
                    _buildMetricField('Views', viewsController),
                    const SizedBox(height: 16),
                    _buildMetricField(
                      'Post Link',
                      postUrlController,
                      isUrl: true,
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: AppColors.cat1Gradient,
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () async {
                            final newMetrics = IdeaMetrics(
                              likes: int.tryParse(likesController.text) ?? 0,
                              comments:
                                  int.tryParse(commentsController.text) ?? 0,
                              views: int.tryParse(viewsController.text) ?? 0,
                              updatedAt: DateTime.now(),
                            );
                            final history = List<IdeaMetrics>.from(
                              idea.metricsHistory ?? [],
                            );
                            history.add(newMetrics);

                            await _ideaService.saveIdea(
                              idea.copyWith(
                                metricsHistory: history,
                                updatedAt: DateTime.now(),
                                postUrl: postUrlController.text.trim().isEmpty
                                    ? idea.postUrl
                                    : postUrlController.text.trim(),
                              ),
                            );
                            if (context.mounted) Navigator.pop(context);
                          },
                          child: const Text(
                            'Save Update',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricField(
    String label,
    TextEditingController controller, {
    bool isUrl = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isUrl ? TextInputType.url : TextInputType.number,
      style: TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.textTertiary),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }
}
