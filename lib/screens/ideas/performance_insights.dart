import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../common_widgets/app_colors.dart';
import '../../common_widgets/app_text_styles.dart';
import '../../models/idea_model.dart';

class PerformanceInsights extends StatelessWidget {
  final List<Idea> ideas;

  const PerformanceInsights({super.key, required this.ideas});

  @override
  Widget build(BuildContext context) {
    if (ideas.isEmpty) return const SizedBox.shrink();

    final engagementRate = _calculateEngagementRate();
    final growth = _calculateWeeklyGrowth();
    final bestPlatform = _findBestPlatform();
    final chartData = _getChartData();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('PERFORMANCE INSIGHTS'),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildEngagementCard(engagementRate),
              const SizedBox(width: 12),
              _buildGrowthCard(growth, chartData),
              const SizedBox(width: 12),
              if (bestPlatform != null) _buildBestPlatformCard(bestPlatform),
            ],
          ),
        ),
      ],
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

  Widget _buildEngagementCard(double rate) {
    return SizedBox(
      height: 140, // Fixed height for alignment
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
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
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.pie_chart_outline_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const Spacer(),
              ],
            ),
            const Spacer(),
            Text(
              '${rate.toStringAsFixed(1)}%',
              style: AppTextStyles.h4.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Engagement Rate',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrowthCard(double growth, List<FlSpot> spots) {
    final isPositive = growth >= 0;
    return SizedBox(
      height: 140, // Fixed height for alignment
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Weekly Growth',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isPositive
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 10,
                        color: isPositive ? AppColors.success : AppColors.error,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${growth.abs().toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isPositive
                              ? AppColors.success
                              : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: spots.isNotEmpty ? spots.length.toDouble() - 1 : 1,
                  minY: 0,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots.isNotEmpty
                          ? spots
                          : [const FlSpot(0, 0), const FlSpot(1, 0)],
                      isCurved: true,
                      color: isPositive ? AppColors.success : AppColors.error,
                      barWidth: 2,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color:
                            (isPositive ? AppColors.success : AppColors.error)
                                .withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBestPlatformCard(Map<String, dynamic> data) {
    return SizedBox(
      height: 140, // Fixed height for alignment
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.cardBackground,
              AppColors.primary.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.warning,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Best Platform',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              data['platform'] ?? 'N/A',
              style: AppTextStyles.h6.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'Avg Engagement: ${(data['rate'] as double).toStringAsFixed(1)}%',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textTertiary,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateEngagementRate() {
    int totalLikes = 0;
    int totalComments = 0;
    int totalViews = 0;

    for (var idea in ideas) {
      if (idea.metricsHistory != null && idea.metricsHistory!.isNotEmpty) {
        final last = idea.metricsHistory!.last;
        totalLikes += last.likes;
        totalComments += last.comments;
        totalViews += last.views;
      }
    }

    if (totalViews == 0) return 0.0;
    return ((totalLikes + totalComments) / totalViews) * 100;
  }

  double _calculateWeeklyGrowth() {
    // Dynamic calculation: Compare current metrics to snapshots from ~7 days ago

    double currentEngagement = 0;
    double pastEngagement = 0;

    final now = DateTime.now();
    // Using 7 days as the period
    final pastDate = now.subtract(const Duration(days: 7));

    for (var idea in ideas) {
      // If no history, assume 0 for past
      if (idea.metricsHistory == null || idea.metricsHistory!.isEmpty) {
        // No history, can't track growth properly, assume 0 contribution to both unless it has current metrics?
        // If it has no history, its stats are effectively 0.
        continue;
      }

      // Current state is the latest entry
      final current = idea.metricsHistory!.last;
      currentEngagement += (current.likes + current.comments);

      // Past state: Find last entry recorded BEFORE pastDate
      // Or the entry closest to pastDate?
      // Ideally, the state of the idea at that exact time.

      IdeaMetrics? pastSnapshot;

      // Assuming chronological order in list
      // Iterate backwards to find the first record that is <= pastDate
      // If all records are newer than pastDate, then pastEngagement was effectively 0 (idea didn't exist or track stats then)

      final history = idea.metricsHistory!;
      for (int i = history.length - 1; i >= 0; i--) {
        if (history[i].updatedAt.isBefore(pastDate) ||
            history[i].updatedAt.isAtSameMomentAs(pastDate)) {
          pastSnapshot = history[i];
          break;
        }
      }

      if (pastSnapshot != null) {
        pastEngagement += (pastSnapshot.likes + pastSnapshot.comments);
      }
      // Else pastEngagement += 0
    }

    if (pastEngagement == 0) {
      if (currentEngagement == 0) return 0.0;
      return 100.0; // Infinite growth technically, capped at 100% or just standard success indicator
    }

    return ((currentEngagement - pastEngagement) / pastEngagement) * 100;
  }

  List<FlSpot> _getChartData() {
    // Aggregate daily engagement totals for the last 30 days?
    // For simplicity: just plot current engagement of all ideas over their history points?
    // Let's create a synthesized list of points.

    // 1. Collect all metric updates from all ideas.
    // 2. Sort by date.
    // 3. Create a running total of engagement.

    List<MapEntry<DateTime, int>> updates = [];

    for (var idea in ideas) {
      if (idea.metricsHistory != null) {
        for (var m in idea.metricsHistory!) {
          updates.add(MapEntry(m.updatedAt, m.likes + m.comments));
        }
      }
    }

    if (updates.isEmpty) return [];

    updates.sort((a, b) => a.key.compareTo(b.key));

    // We need to accumulate? No, metricsHistory usually stores snapshots of total likes/comments for that idea.
    // But for *different* ideas, we need to sum them up at any given point in time.
    // This is complex T-SQL style logic.

    // Approximation: Just take the last 7 updates across the board and plot them?
    // Or just use the updates. limited to last 10 points.

    // Better Approximation: Plot the running average?
    // Let's just Map the sorted updates to spots (index, value).
    // This shows the *trend of updates*, which is roughly what user wants - is it going up?

    // However, different ideas have different baselines.
    // Let's just return a simple list of the aggregated total engagement (likes+comments) at 5 points in time (e.g. 4 weeks ago, 3 weeks, 2 weeks, 1 week, now).

    List<FlSpot> spots = [];
    final now = DateTime.now();

    for (int i = 4; i >= 0; i--) {
      // Points: 4 weeks ago, 3 weeks ago, ..., 0 weeks ago (now)
      final date = now.subtract(Duration(days: i * 7));
      double total = 0;

      for (var idea in ideas) {
        if (idea.metricsHistory == null || idea.metricsHistory!.isEmpty) {
          continue;
        }

        final sortedHistory = List<IdeaMetrics>.from(idea.metricsHistory!)
          ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

        IdeaMetrics? metricAtDate;
        for (var m in sortedHistory.reversed) {
          if (m.updatedAt.isBefore(date) ||
              m.updatedAt.isAtSameMomentAs(date)) {
            metricAtDate = m;
            break;
          }
        }

        if (metricAtDate != null) {
          total += (metricAtDate.likes + metricAtDate.comments);
        }
      }
      spots.add(FlSpot((4 - i).toDouble(), total));
    }

    return spots;
  }

  Map<String, dynamic>? _findBestPlatform() {
    final Map<String, List<Idea>> byPlatform = {};
    for (var idea in ideas) {
      if (idea.platform != null && idea.platform!.isNotEmpty) {
        byPlatform.putIfAbsent(idea.platform!, () => []).add(idea);
      }
    }

    if (byPlatform.isEmpty) return null;

    String bestPlatform = '';
    double bestRate = -1;

    byPlatform.forEach((platform, ideaList) {
      int likes = 0;
      int comments = 0;
      int views = 0;

      for (var i in ideaList) {
        if (i.metricsHistory != null && i.metricsHistory!.isNotEmpty) {
          final last = i.metricsHistory!.last;
          likes += last.likes;
          comments += last.comments;
          views += last.views;
        }
      }

      if (views > 0) {
        final rate = (likes + comments) / views * 100;
        if (rate > bestRate) {
          bestRate = rate;
          bestPlatform = platform;
        }
      }
    });

    if (bestRate == -1) return null;

    return {'platform': bestPlatform, 'rate': bestRate};
  }
}
