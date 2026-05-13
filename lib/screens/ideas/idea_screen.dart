import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/notification_service.dart';
import '../../common_widgets/app_colors.dart';
import '../../common_widgets/app_text_styles.dart';
import '../../services/idea_service.dart';
import '../../models/idea_model.dart';
import 'idea_detail_screen.dart';
import 'reuse_idea_screen.dart';
import 'edit_idea_screen.dart';
import 'reused_detail_screen.dart';
import 'add_idea_screen.dart';
import '../../common_widgets/shimmer_screens.dart';

class IdeasHubScreen extends StatefulWidget {
  const IdeasHubScreen({super.key});

  @override
  State<IdeasHubScreen> createState() => _IdeasHubScreenState();
}

class _IdeasHubScreenState extends State<IdeasHubScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final IdeaService _ideaService = IdeaService();

  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Periodically refresh the UI so "Mark as Posted" appears immediately
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Idea>>(
      stream: _ideaService.getIdeasStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      CupertinoIcons.exclamationmark_triangle_fill,
                      color: AppColors.error,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Connection Error',
                      style: AppTextStyles.h6.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: AppColors.cat1Gradient,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: ElevatedButton(
                        onPressed: () => setState(() {}),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          'Retry',
                          style: TextStyle(
                            color: AppColors.isDark
                                ? AppColors.black
                                : AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final isLoading =
            snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData;
        final allLibraryIdeas = snapshot.data ?? [];
        final reusedIdeas = allLibraryIdeas.where((i) => i.isReused).toList();
        final topLibraryIdeas = List<Idea>.from(allLibraryIdeas)
          ..sort((a, b) {
            final viewsA = a.metricsHistory?.lastOrNull?.views ?? 0;
            final viewsB = b.metricsHistory?.lastOrNull?.views ?? 0;
            return viewsB.compareTo(viewsA);
          });
        final filteredTopIdeas = topLibraryIdeas
            .where((i) => (i.metricsHistory?.length ?? 0) > 0)
            .take(5)
            .toList();

        final bool hasAnyIdeas = allLibraryIdeas.isNotEmpty;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            elevation: 0,
            title: Text(
              'Ideas Library',
              style: AppTextStyles.h5.copyWith(
                color: Theme.of(context).textTheme.titleLarge?.color,
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground.withOpacity(
                    0.5,
                  ), // Match card luminance logic
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TabBar(
                  controller: _tabController,
                  labelColor: AppColors.black,
                  unselectedLabelColor: AppColors.textTertiary,
                  indicator: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        AppColors.vibrantPurple,
                        AppColors.vibrantGreen,
                        AppColors.vibrantPink,
                        AppColors.vibrantBlue,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                  dividerColor: AppColors.transparent,
                  tabs: [
                    _buildTab('All', allLibraryIdeas.length, isLoading),
                    _buildTab('Reused', reusedIdeas.length, isLoading),
                    _buildTab('Top', filteredTopIdeas.length, isLoading),
                  ],
                ),
              ),
            ),
          ),
          body: isLoading
              ? ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 16,
                  ),
                  itemCount: 6,
                  itemBuilder: (context, index) => const IdeaCardShimmer(),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildIdeaList(
                      allLibraryIdeas,
                      isTotalLibraryEmpty: !hasAnyIdeas,
                    ),
                    _buildIdeaList(
                      reusedIdeas,
                      isTotalLibraryEmpty: !hasAnyIdeas,
                    ),
                    _buildIdeaList(
                      filteredTopIdeas,
                      isTotalLibraryEmpty: !hasAnyIdeas,
                    ),
                  ],
                ),
          floatingActionButton: (!isLoading && hasAnyIdeas)
              ? Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: AppColors.cat1Gradient,
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: FloatingActionButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddIdeaScreen(),
                        ),
                      );
                    },
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    highlightElevation: 0,
                    child: Icon(
                      CupertinoIcons.add,
                      color: AppColors.isDark
                          ? AppColors.black
                          : AppColors.white,
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _buildIdeaList(
    List<Idea> tabIdeas, {
    required bool isTotalLibraryEmpty,
  }) {
    if (tabIdeas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/empty-idea-illustration.png', width: 180),
            const SizedBox(height: 16),
            Text(
              'No ideas found',
              style: TextStyle(color: AppColors.textTertiary),
            ),
            if (isTotalLibraryEmpty) ...[
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: AppColors.cat1Gradient,
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddIdeaScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Add new idea',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(10, 16, 10, 60),
      itemCount: tabIdeas.length,
      itemBuilder: (context, index) {
        final idea = tabIdeas[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: const Color(
              0xFF2D3346,
            ).withOpacity(0.8), // 4-6% lighter than background
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.05),
                blurRadius: 1,
                offset: const Offset(0, 0),
                spreadRadius: 0,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: Container(color: Colors.transparent),
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => idea.isReused
                          ? ReusedDetailScreen(ideaId: idea.id)
                          : IdeaDetailScreen(ideaId: idea.id),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row: Status, Date, Menu
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              _buildStatusBadge(idea.status),
                              if (idea.status == IdeaStatus.planned &&
                                  idea.plannedDetails != null) ...[
                                const SizedBox(width: 8),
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
                            ],
                          ),
                          PopupMenuButton<String>(
                            icon: Icon(
                              Icons.more_vert,
                              color: AppColors.textTertiary,
                            ),
                            color: AppColors.cardBackground,
                            onSelected: (value) {
                              if (value == 'edit') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        EditIdeaScreen(idea: idea),
                                  ),
                                );
                              } else if (value == 'delete') {
                                _showDeleteConfirmation(context, idea);
                              }
                            },
                            itemBuilder: (BuildContext context) => [
                              PopupMenuItem<String>(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.edit_outlined,
                                      size: 20,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Edit',
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuItem<String>(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.delete_outline,
                                      size: 20,
                                      color: AppColors.error,
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Delete',
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Content Row: Image + Text
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (idea.thumbnailUrl != null &&
                              idea.thumbnailUrl!.isNotEmpty) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                idea.thumbnailUrl!,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const SizedBox(),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  idea.title.isNotEmpty
                                      ? idea.title
                                      : "New Idea",
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (idea.text.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    idea.text,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (idea.platform != null) ...[
                            _buildTag(idea.platform!, AppColors.primary),
                            const SizedBox(width: 8),
                          ],
                          if (idea.contentType != null) ...[
                            _buildTag(idea.contentType!, AppColors.success),
                            const SizedBox(width: 8),
                          ],
                          if (idea.isReused) ...[
                            _buildTag('REUSED', AppColors.primary),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                      if (idea.tags.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: idea.tags
                                .map(
                                  (tag) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: _buildTag(
                                      '#$tag',
                                      AppColors.textTertiary,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildCardAction(
                              label: 'Reused',
                              icon: CupertinoIcons.refresh,
                              color: AppColors.accent1,
                              isPrimary: false, // Secondary Action
                              onTap: () => _handleReuse(context, idea),
                            ),
                          ),
                          ...(() {
                            bool isPastSchedule = false;
                            if (idea.status == IdeaStatus.planned &&
                                idea.plannedDetails != null) {
                              if (!DateTime.now().isBefore(
                                idea.plannedDetails!.scheduleDate,
                              )) {
                                isPastSchedule = true;
                              }
                            }

                            if (idea.status != IdeaStatus.posted) {
                              return [
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildCardAction(
                                    label: isPastSchedule
                                        ? 'Mark as Posted'
                                        : (idea.status == IdeaStatus.planned
                                              ? 'Reschedule'
                                              : 'Plan'),
                                    icon: isPastSchedule
                                        ? CupertinoIcons.check_mark_circled
                                        : CupertinoIcons.calendar,
                                    gradient: AppColors.cat2Gradient,
                                    gradientBorderAndText: false,
                                    color: null,
                                    isPrimary: true, // Primary Action
                                    onTap: () async {
                                      if (isPastSchedule) {
                                        await _ideaService.saveIdea(
                                          idea.copyWith(
                                            status: IdeaStatus.posted,
                                            updatedAt: DateTime.now(),
                                          ),
                                        );
                                        await NotificationService.cancelReminder(
                                          idea.id,
                                        );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Marked as posted!',
                                              ),
                                            ),
                                          );
                                        }
                                      } else {
                                        _handlePlan(context, idea);
                                      }
                                    },
                                  ),
                                ),
                              ];
                            }
                            return <Widget>[];
                          }()),
                        ],
                      ),
                      if (idea.status == IdeaStatus.posted) ...[
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            _buildMetricMini(
                              CupertinoIcons.eye,
                              _formatCount(
                                (idea.metricsHistory?.lastOrNull?.views ?? 0)
                                    .toDouble(),
                              ),
                            ),
                            const SizedBox(width: 24),
                            _buildMetricMini(
                              CupertinoIcons.heart,
                              _formatCount(
                                (idea.metricsHistory?.lastOrNull?.likes ?? 0)
                                    .toDouble(),
                              ),
                            ),
                            const SizedBox(width: 24),
                            _buildMetricMini(
                              CupertinoIcons.chat_bubble,
                              _formatCount(
                                (idea.metricsHistory?.lastOrNull?.comments ?? 0)
                                    .toDouble(),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Widget _buildMetricMini(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textTertiary),
        const SizedBox(width: 4),
        Text(
          value,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textTertiary,
            fontSize: 11,
          ),
        ),
      ],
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
        color = AppColors.primary;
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

  Widget _buildCardAction({
    required String label,
    required IconData icon,
    Color? color,
    List<Color>? gradient,
    bool gradientBorderAndText = false,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    final bool hasGradient = gradient != null;
    final bool useGradientBorder = hasGradient && gradientBorderAndText;

    Widget content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          color: (useGradientBorder)
              ? AppColors.textPrimary
              : ((hasGradient || isPrimary)
                    ? (AppColors.isDark ? AppColors.black : AppColors.white)
                    : color),
          size: 16,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            color: (useGradientBorder)
                ? AppColors.textPrimary
                : ((hasGradient || isPrimary)
                      ? (AppColors.isDark ? AppColors.black : AppColors.white)
                      : color),
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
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
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: useGradientBorder
            ? BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(8),
              )
            : BoxDecoration(
                color: hasGradient
                    ? null
                    : (isPrimary ? color : color?.withOpacity(0.05)),
                gradient: hasGradient
                    ? LinearGradient(
                        colors: gradient,
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      )
                    : null,
                borderRadius: BorderRadius.circular(8),
                border: hasGradient
                    ? null
                    : Border.all(
                        color: isPrimary ? color! : color!.withOpacity(0.3),
                        width: 1.5,
                      ),
              ),
        child: Container(
          margin: useGradientBorder
              ? const EdgeInsets.all(1.5)
              : EdgeInsets.zero,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: useGradientBorder
              ? BoxDecoration(
                  color: AppColors.cardBackground.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(6.5),
                )
              : null,
          child: content,
        ),
      ),
    );
  }

  Widget _buildTab(String label, int count, bool isLoading) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label),
          if (!isLoading) ...[
            const SizedBox(width: 4),
            Text(
              '($count)',
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _handlePlan(BuildContext context, Idea idea) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null && mounted) {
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

        if (mounted) {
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
  }

  void _handleReuse(BuildContext context, Idea idea) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReuseIdeaScreen(originalIdea: idea),
      ),
    );
  }

  Future<void> _showDeleteConfirmation(BuildContext context, Idea idea) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: Text(
          'Delete Idea',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Are you sure you want to delete this idea?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      try {
        await _ideaService.deleteIdea(idea.id);
        await NotificationService.cancelReminder(idea.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Idea deleted successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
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
}
