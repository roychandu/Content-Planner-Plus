import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../common_widgets/app_colors.dart';
import '../../common_widgets/app_text_styles.dart';
import '../../services/idea_service.dart';
import '../../models/idea_model.dart';
import 'idea_detail_screen.dart';
import 'reused_edit_screen.dart';
import '../../services/notification_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'performance_insights.dart';

class ReusedDetailScreen extends StatelessWidget {
  final String ideaId;
  final IdeaService _ideaService = IdeaService();

  ReusedDetailScreen({super.key, required this.ideaId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Reused Ideas Evolution',
          style: AppTextStyles.h5.copyWith(color: AppColors.textPrimary),
        ),
        actions: [
          StreamBuilder<List<Idea>>(
            stream: _ideaService.getIdeasStream(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox();
              final ideasList = snapshot.data!;
              final idea = ideasList.firstWhere(
                (i) => i.id == ideaId,
                orElse: () => ideasList.first,
              );

              return TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReusedEditScreen(idea: idea),
                    ),
                  );
                },
                child: Text(
                  'Edit',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Idea>>(
        stream: _ideaService.getIdeasStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final ideasList = snapshot.data ?? [];
          final currentIdea = ideasList.firstWhere(
            (i) => i.id == ideaId,
            orElse: () => Idea(
              id: '',
              text: '',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

          if (currentIdea.id.isEmpty) {
            return const Center(child: Text('Idea not found'));
          }

          // Find root
          final rootId = currentIdea.originalIdeaId ?? currentIdea.id;
          final rootIdea = ideasList.firstWhere(
            (i) => i.id == rootId,
            orElse: () => currentIdea,
          );

          final versions = ideasList
              .where((i) => i.originalIdeaId == rootId || i.id == rootId)
              .toList();

          // Sort versions: root first, then by date created
          versions.sort((a, b) {
            if (a.id == rootId) return -1;
            if (b.id == rootId) return 1;
            return a.createdAt.compareTo(b.createdAt);
          });

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('ORIGINAL IDEA'),
                const SizedBox(height: 16),
                _buildOriginalCard(context, rootIdea),
                const SizedBox(height: 32),
                PerformanceInsights(ideas: versions),
                const SizedBox(height: 32),
                _buildSectionHeader('REUSED VERSIONS'),
                const SizedBox(height: 24),
                _buildTimeline(context, versions, rootIdea),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTextStyles.caption.copyWith(
        color: AppColors.textTertiary,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildOriginalCard(BuildContext context, Idea rootIdea) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (rootIdea.thumbnailUrl != null &&
              rootIdea.thumbnailUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
              ),
              child: Image.network(
                rootIdea.thumbnailUrl!,
                width: double.infinity,
                fit: BoxFit.fitWidth,
              ),
            )
          else
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.textDisabled.withOpacity(0.5),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
              ),
              child: Icon(Icons.image, size: 48, color: AppColors.divider),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      CupertinoIcons.lightbulb_fill,
                      color: AppColors.warning,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ROOT CONCEPT',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  rootIdea.title.isNotEmpty ? rootIdea.title : 'Main Idea',
                  style: AppTextStyles.h5.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  rootIdea.text,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Created ${DateFormat('MMMM d, yyyy').format(rootIdea.createdAt)}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => IdeaDetailScreen(
                              ideaId: rootIdea.id,
                              showReuseButton: false,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.cardBackground,
                        foregroundColor: AppColors.warning,
                        elevation: 0,
                        side: BorderSide(color: AppColors.divider),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('View Original'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(
    BuildContext context,
    List<Idea> versions,
    Idea rootIdea,
  ) {
    // Only show child versions in timeline if root is displayed above
    final childVersions = versions.where((v) => v.id != rootIdea.id).toList();

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: childVersions.length,
      itemBuilder: (context, index) {
        final item = childVersions[index];
        final isLast = index == childVersions.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTimelineIcon(item, isLast),
              const SizedBox(width: 20),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: _buildVersionCard(context, item, rootIdea),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimelineIcon(Idea item, bool isLast) {
    IconData icon;
    Color color;

    switch (item.platform?.toLowerCase()) {
      case 'twitter':
      case 'threads':
        icon = CupertinoIcons.doc_text_fill;
        color = AppColors.vibrantYellow;
        break;
      case 'linkedin':
        icon = CupertinoIcons.text_quote;
        color = AppColors.vibrantYellow;
        break;
      case 'instagram':
      case 'tiktok':
      case 'youtube':
        icon = CupertinoIcons.film_fill;
        color = AppColors.elevated;
        break;
      default:
        icon = CupertinoIcons.refresh;
        color = AppColors.primary;
    }

    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(icon, color: Colors.black87, size: 24),
        ),
        if (!isLast)
          Expanded(child: Container(width: 2, color: AppColors.divider)),
      ],
    );
  }

  Widget _buildVersionCard(BuildContext context, Idea item, Idea rootIdea) {
    String statusLabel;
    Color statusColor;

    switch (item.status) {
      case IdeaStatus.posted:
        statusLabel = 'POSTED';
        statusColor = AppColors.success;
        break;
      case IdeaStatus.planned:
        statusLabel = 'SCHEDULED';
        statusColor = AppColors.warning;
        break;
      default:
        statusLabel = 'DRAFT';
        statusColor = AppColors.textTertiary;
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                IdeaDetailScreen(ideaId: item.id, showReuseButton: false),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardBackground.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(AppColors.isDark ? 0.2 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.platform ?? "Platform"} ${item.contentType ?? ""}',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.status == IdeaStatus.planned &&
                              item.plannedDetails != null
                          ? 'Scheduled for ${DateFormat('EEEE').format(item.plannedDetails!.scheduleDate)}'
                          : 'Reused ${DateFormat('d days ago').format(item.createdAt)}', // Simplification for demo
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '"${item.text}"',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            _buildComparisonSection(item, rootIdea),
            const SizedBox(height: 16),
            if (item.tags.isNotEmpty)
              Wrap(
                spacing: 8,
                children: item.tags
                    .take(2)
                    .map(
                      (tag) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '#$tag',
                          style: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 12),
            if (item.status == IdeaStatus.planned)
              Row(
                children: [
                  Icon(
                    CupertinoIcons.time,
                    size: 14,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat(
                      'hh:mm a',
                    ).format(item.plannedDetails!.scheduleDate),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    CupertinoIcons.person_2,
                    size: 14,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Professional',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),
            Divider(color: AppColors.divider),
            const SizedBox(height: 12),
            if (item.status == IdeaStatus.posted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showMetricsUpdate(context, item),
                  icon: const Icon(CupertinoIcons.graph_square, size: 16),
                  label: const Text('Update Performance'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success.withOpacity(0.1),
                    foregroundColor: AppColors.success,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: AppColors.success.withOpacity(0.3),
                      ),
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _rescheduleContent(context, item),
                  icon: const Icon(CupertinoIcons.calendar, size: 16),
                  label: Text(
                    item.status == IdeaStatus.planned
                        ? 'Reschedule'
                        : 'Schedule',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warning.withOpacity(0.1),
                    foregroundColor: AppColors.warning,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: AppColors.warning.withOpacity(0.3),
                      ),
                    ),
                  ),
                ),
              ),
            if (item.postUrl != null && item.postUrl!.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final uri = Uri.parse(item.postUrl!);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    }
                  },
                  icon: const Icon(CupertinoIcons.link, size: 16),
                  label: const Text('Open Post'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: BorderSide(
                      color: AppColors.textSecondary.withOpacity(0.3),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ],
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
                            backgroundColor: AppColors.transparent,
                            shadowColor: AppColors.transparent,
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
                              color: AppColors.black,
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

  Future<void> _rescheduleContent(BuildContext context, Idea idea) async {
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
            ? TimeOfDay.fromDateTime(idea.plannedDetails!.scheduleDate)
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
        await NotificationService.scheduleIdeaReminder(updatedIdea);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Scheduled for ${DateFormat('MMM dd, HH:mm').format(scheduleDateTime)}!',
              ),
            ),
          );
        }
      }
    }
  }

  Widget _buildComparisonSection(Idea current, Idea root) {
    List<Widget> changes = [];

    if (current.title != root.title) {
      changes.add(_buildChangeRow('Title', root.title, current.title));
    }

    if (current.text != root.text) {
      changes.add(_buildChangeRow('Content', 'Original Text', 'Revised Text'));
    }

    if (current.platform != root.platform) {
      changes.add(
        _buildChangeRow(
          'Platform',
          root.platform ?? 'None',
          current.platform ?? 'None',
        ),
      );
    }

    if (current.contentType != root.contentType) {
      changes.add(
        _buildChangeRow(
          'Format',
          root.contentType ?? 'None',
          current.contentType ?? 'None',
        ),
      );
    }

    if (changes.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CHANGES FROM ORIGINAL',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 12),
        ...changes,
      ],
    );
  }

  Widget _buildChangeRow(String label, String oldVal, String newVal) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              '$label:',
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  oldVal.isEmpty ? "Empty" : oldVal,
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                    decoration: TextDecoration.lineThrough,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    Icons.arrow_right_alt,
                    size: 14,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  newVal,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
