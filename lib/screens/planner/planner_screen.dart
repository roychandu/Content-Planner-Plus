import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../common_widgets/app_colors.dart';
import '../../common_widgets/app_text_styles.dart';
import '../../services/idea_service.dart';
import '../../services/notification_service.dart';
import '../../models/idea_model.dart';
import '../ideas/idea_detail_screen.dart';
import '../../common_widgets/shimmer_screens.dart';
import 'calendar_view.dart';

class PlannerScreen extends StatelessWidget {
  final IdeaService _ideaService = IdeaService();
  PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Idea>>(
      stream: _ideaService.getIdeasStream(),
      builder: (context, snapshot) {
        final isLoading =
            snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData;
        final ideasList = snapshot.data ?? [];
        final plannedIdeas = ideasList
            .where((i) => i.status == IdeaStatus.planned)
            .toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            title: Text(
              'Planner',
              style: AppTextStyles.h5.copyWith(color: AppColors.textPrimary),
            ),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.calendar_month,
                  color: AppColors.primary,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CalendarViewScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: _buildBody(context, isLoading, ideasList, plannedIdeas),
          floatingActionButton: plannedIdeas.isEmpty
              ? null
              : Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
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
                    heroTag: 'planner_fab',
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    highlightElevation: 0,
                    onPressed: () => _showIdeaPickerSheet(context, ideasList),
                    child: const Icon(Icons.add, color: AppColors.black),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    bool isLoading,
    List<Idea> ideasList,
    List<Idea> plannedIdeas,
  ) {
    if (isLoading) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: 3,
        itemBuilder: (context, index) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: ShimmerPlaceholder(width: 120, height: 16),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 10),
              child: Row(
                children: List.generate(
                  3,
                  (index) => const Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: PlannedIdeaCardShimmer(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      );
    }

    if (plannedIdeas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/empty-planner-illustration.png', width: 180),
            const SizedBox(height: 16),
            Text(
              'No content scheduled',
              style: TextStyle(color: AppColors.textTertiary),
            ),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: AppColors.cat1Gradient,
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ElevatedButton(
                onPressed: () => _showIdeaPickerSheet(context, ideasList),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Pick an idea from Hub',
                  style: TextStyle(color: AppColors.black),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Group ideas by date
    final grouped = <DateTime, List<Idea>>{};
    for (var idea in plannedIdeas) {
      if (idea.plannedDetails != null) {
        final date = DateTime(
          idea.plannedDetails!.scheduleDate.year,
          idea.plannedDetails!.scheduleDate.month,
          idea.plannedDetails!.scheduleDate.day,
        );
        grouped.putIfAbsent(date, () => []).add(idea);
      }
    }

    final sortedDates = grouped.keys.toList()..sort();

    // Calculate global offsets for each date to keep gradient sequence across entire page
    final dateOffsets = <DateTime, int>{};
    int totalCount = 0;
    for (var date in sortedDates) {
      dateOffsets[date] = totalCount;
      totalCount += grouped[date]!.length;
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 16, bottom: 60),
      itemCount: sortedDates.length,
      itemBuilder: (context, index) {
        final date = sortedDates[index];
        final ideas = grouped[date]!;
        final baseIndex = dateOffsets[date] ?? 0;
        final isToday =
            date.day == DateTime.now().day &&
            date.month == DateTime.now().month &&
            date.year == DateTime.now().year;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: Text(
                isToday ? 'TODAY' : DateFormat('EEEE, MMM d').format(date),
                style: TextStyle(
                  color: isToday ? AppColors.primary : AppColors.textTertiary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 10),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: ideas.asMap().entries.map((entry) {
                    final i = entry.key;
                    final idea = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: _buildPlannedIdeaCard(
                        context,
                        idea,
                        baseIndex + i,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  void _showIdeaPickerSheet(BuildContext screenContext, List<Idea> allIdeas) {
    showModalBottomSheet(
      context: screenContext,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final availableIdeas = allIdeas
            .where((i) => i.status != IdeaStatus.posted)
            .toList();

        return Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Select Idea to Schedule',
                style: AppTextStyles.h6.copyWith(color: AppColors.textPrimary),
              ),
            ),
            Expanded(
              child: availableIdeas.isEmpty
                  ? Center(
                      child: Text(
                        'No ideas available to plan',
                        style: TextStyle(color: AppColors.textTertiary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: availableIdeas.length,
                      itemBuilder: (context, index) {
                        final idea = availableIdeas[index];
                        return ListTile(
                          title: Text(
                            idea.title.isNotEmpty ? idea.title : idea.text,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (idea.isReused
                                              ? AppColors.accent1
                                              : AppColors.warning)
                                          .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color:
                                        (idea.isReused
                                                ? AppColors.accent1
                                                : AppColors.warning)
                                            .withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  idea.isReused ? 'REUSED' : 'ORIGINAL',
                                  style: TextStyle(
                                    color: idea.isReused
                                        ? AppColors.accent1
                                        : AppColors.warning,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                idea.platform ?? 'No Platform',
                                style: const TextStyle(
                                  color: AppColors.textTertiary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            _handleScheduleFromPicker(screenContext, idea);
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleScheduleFromPicker(
    BuildContext context,
    Idea idea,
  ) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      if (!context.mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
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

        // Map notification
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
  }

  Widget _buildPlannedIdeaCard(BuildContext context, Idea idea, int index) {
    // Specific gradients as requested - now used sequentially based on index
    // Desaturated gradients (25% less saturation)
    final gradients = [
      const LinearGradient(
        colors: [AppColors.plannerBlue1, AppColors.plannerBlue2],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        stops: [0.0, 0.9535],
      ),
      const LinearGradient(
        colors: [AppColors.plannerRed1, AppColors.plannerRed2],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        stops: [0.0732, 0.9567],
      ),
      const LinearGradient(
        colors: [AppColors.plannerDarkRed1, AppColors.plannerDarkRed2],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        stops: [0.0327, 0.9808],
      ),
    ];
    final gradient = gradients[index % gradients.length];

    final scheduleDate = idea.plannedDetails?.scheduleDate;
    final scheduleTime = idea.plannedDetails?.scheduleTime;
    final formattedDateTime = scheduleDate != null
        ? "${DateFormat('MMM d').format(scheduleDate)}${scheduleTime != null ? ', $scheduleTime' : ''}"
        : "";

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => IdeaDetailScreen(ideaId: idea.id),
          ),
        );
      },
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Background Gradient
            Positioned.fill(
              child: Container(decoration: BoxDecoration(gradient: gradient)),
            ),
            // Dark Overlay 10%
            Positioned.fill(
              child: Container(color: AppColors.black.withOpacity(0.1)),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      height: 100,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          idea.thumbnailUrl != null &&
                                  idea.thumbnailUrl!.isNotEmpty
                              ? Image.network(
                                  idea.thumbnailUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _buildPlaceholderHeader(),
                                )
                              : _buildPlaceholderHeader(),
                          // Subtle Grid Overlay for techie look
                          Positioned.fill(
                            child: CustomPaint(painter: GridPainter()),
                          ),
                          // Platform Icon Overlay
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.black.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                _getPlatformIcon(idea.platform),
                                color: AppColors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    left: 12,
                    right: 12,
                    top: 4,
                    bottom: 2,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        idea.title.isNotEmpty ? idea.title : idea.text,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${idea.platform ?? 'Platform'} • ${idea.contentType ?? 'shorts'}",
                        style: TextStyle(
                          color: AppColors.white.withOpacity(0.7),
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formattedDateTime.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.vibrantGreen, // Bright neon green
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      // "View" Button
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Text(
                          'View',
                          style: TextStyle(
                            color: AppColors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getPlatformIcon(String? platform) {
    if (platform == null) return Icons.device_hub;
    final p = platform.toLowerCase();
    if (p.contains('youtube')) return Icons.play_circle_filled;
    if (p.contains('tiktok')) return Icons.music_note;
    if (p.contains('instagram')) return CupertinoIcons.camera_fill;
    return Icons.device_hub;
  }

  Widget _buildPlaceholderHeader() {
    return Container(
      color: AppColors.black.withOpacity(0.26),
      child: const Icon(CupertinoIcons.photo, color: AppColors.divider, size: 40),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.white.withOpacity(0.05)
      ..strokeWidth = 0.5;

    const spacing = 12.0;
    for (double i = 0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
