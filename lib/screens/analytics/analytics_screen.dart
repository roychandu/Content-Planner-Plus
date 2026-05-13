import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../common_widgets/app_colors.dart';
import '../../common_widgets/app_text_styles.dart';
import '../../services/idea_service.dart';
import '../../models/idea_model.dart';
import '../ideas/idea_detail_screen.dart';
import '../../common_widgets/shimmer_screens.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final IdeaService _ideaService = IdeaService();
  late PageController _pageController;
  int _currentPage = 0;
  int _absolutePage = 500;
  Timer? _carouselTimer;
  int _topPerformersCount = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.98,
      initialPage: _absolutePage,
    );
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _carouselTimer?.cancel();
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_topPerformersCount > 1 && _pageController.hasClients) {
        _absolutePage++;
        _pageController.animateToPage(
          _absolutePage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        // Using theme default
        elevation: 0,
        title: Text(
          'Analytics',
          style: AppTextStyles.h5.copyWith(
            color: theme.textTheme.titleLarge?.color,
          ),
        ),
      ),
      body: StreamBuilder<List<Idea>>(
        stream: _ideaService.getIdeasStream(),
        builder: (context, snapshot) {
          final isLoading =
              snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData;
          final ideasList = snapshot.data ?? [];

          final postedIdeas = ideasList
              .where((i) => i.status == IdeaStatus.posted)
              .toList();

          final topIdeas = List<Idea>.from(postedIdeas);
          topIdeas.sort((a, b) {
            final viewsA = a.metricsHistory?.lastOrNull?.views ?? 0;
            final viewsB = b.metricsHistory?.lastOrNull?.views ?? 0;
            return viewsB.compareTo(viewsA);
          });

          final topPerformers = topIdeas.take(3).toList();
          _topPerformersCount = topPerformers.length;

          final needsUpdate = postedIdeas
              .where((i) => (i.metricsHistory?.length ?? 0) == 0)
              .toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'Top Performing Ideas',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (isLoading)
                  const CarouselShimmer()
                else if (topIdeas.isEmpty)
                  SizedBox(
                    width: double.infinity,
                    height: 150,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                'assets/empty-idea-illustration.png',
                                width: 140,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'No performance data yet.',
                              style: TextStyle(color: AppColors.textTertiary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  Column(
                    children: [
                      SizedBox(
                        height: 200,
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: 1000,
                          onPageChanged: (index) {
                            _absolutePage = index;
                            setState(() {
                              _currentPage = index % topPerformers.length;
                            });
                          },
                          itemBuilder: (context, index) {
                            final idea =
                                topPerformers[index % topPerformers.length];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: _buildTopIdeaCard(context, idea),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          topPerformers.length,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _currentPage == index
                                  ? AppColors.primary
                                  : AppColors.textTertiary.withOpacity(0.3),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 32),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Performance Snapshot',
                        style: AppTextStyles.h6.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      isLoading
                          ? const StatCardShimmer()
                          : _buildSnapshotCards(topIdeas),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'PERFORMANCE OVERVIEW',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textTertiary,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            '${postedIdeas.length} TOTAL POSTS',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      isLoading
                          ? const ChartShimmer()
                          : _buildOverviewChart(topIdeas.take(5).toList()),
                      const SizedBox(height: 32),
                      Text(
                        'Needs Performance Update',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (isLoading)
                        Column(
                          children: List.generate(
                            2,
                            (_) => const IdeaCardShimmer(),
                          ),
                        )
                      else if (needsUpdate.isEmpty)
                        SizedBox(
                          width: double.infinity,
                          height: 150,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/empty-recent-idea-illustration.png',
                                  width: 140,
                                  height: 100,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'All metrics are up to date! ✨',
                                  style: TextStyle(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...needsUpdate.map(
                          (idea) => _buildUpdateCard(context, idea),
                        ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewChart(List<Idea> topIdeas) {
    double maxViews = 0;
    for (var idea in topIdeas) {
      final views = (idea.metricsHistory?.lastOrNull?.views ?? 0).toDouble();
      if (views > maxViews) maxViews = views;
    }

    // Add 20% buffer to maxY so bars don't hit the very top, or default to 100
    final dynamicMaxY = maxViews > 0 ? maxViews * 1.2 : 100.0;

    return Container(
      height: 220,
      padding: const EdgeInsets.fromLTRB(10, 24, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: dynamicMaxY,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => Colors
                  .transparent, // Fully transparent for "on the line" look
              tooltipPadding: EdgeInsets.zero,
              tooltipMargin: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                if (rod.toY <= 2 &&
                    (topIdeas[groupIndex].metricsHistory?.lastOrNull?.views ??
                            0) ==
                        0) {
                  return null; // Don't show "0" or "2" for empty data
                }
                return BarTooltipItem(
                  _formatCount(rod.toY),
                  TextStyle(
                    color: AppColors.primary.withOpacity(0.9),
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index >= 0 && index < topIdeas.length) {
                    final platform = topIdeas[index].platform ?? '';
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        platform,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }
                  return const SizedBox();
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox();
                  return Text(
                    _formatCount(value),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 9,
                    ),
                  );
                },
                reservedSize: 35,
                interval: dynamicMaxY > 0 ? dynamicMaxY / 4 : 25,
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: dynamicMaxY > 0 ? dynamicMaxY / 4 : 25,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: Colors.white.withOpacity(0.05), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          barGroups: topIdeas.asMap().entries.map((entry) {
            final idx = entry.key;
            final idea = entry.value;
            final views = (idea.metricsHistory?.lastOrNull?.views ?? 0)
                .toDouble();
            return BarChartGroupData(
              x: idx,
              showingTooltipIndicators: [0], // Always show the count on top
              barRods: [
                BarChartRodData(
                  toY: views > 0
                      ? views
                      : 2, // Slight height for visibility if 0
                  color: AppColors.primary,
                  width: 20,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: dynamicMaxY,
                    color: Colors.white.withOpacity(0.03),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  double _calculateEngagementRate(List<Idea> ideas) {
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

  Map<String, dynamic>? _findBestPlatform(List<Idea> ideas) {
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

  Widget _buildSnapshotCards(List<Idea> ideas) {
    int totalViews = 0;
    int totalLikes = 0;

    for (var idea in ideas) {
      if (idea.metricsHistory != null && idea.metricsHistory!.isNotEmpty) {
        totalViews += idea.metricsHistory!.last.views;
        totalLikes += idea.metricsHistory!.last.likes;
      }
    }

    // Base performance indicators on the "Performance Overview" (Top 5 Ideas)
    final top5Ideas = ideas.take(5).toList();
    final bestPlatformData = _findBestPlatform(top5Ideas);
    final engagementRate = _calculateEngagementRate(top5Ideas);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Views',
                _formatCount(totalViews.toDouble()),
                CupertinoIcons.eye_fill,
                AppColors.vibrantYellow,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Total Likes',
                _formatCount(totalLikes.toDouble()),
                CupertinoIcons.heart_fill,
                AppColors.vibrantPink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Engagement',
                '${engagementRate.toStringAsFixed(1)}%',
                CupertinoIcons.graph_circle_fill,
                AppColors.vibrantCyan,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Best Platform',
                bestPlatformData != null
                    ? bestPlatformData['platform'].toString().toUpperCase()
                    : 'N/A',
                CupertinoIcons.star_fill,
                AppColors.vibrantOrange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppColors.vibrantPurple,
            AppColors.vibrantGreen,
            AppColors.vibrantPink,
            AppColors.vibrantBlue,
          ],
          stops: [0.0742, 0.4484, 0.7976, 1.0],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.black, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.black,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value.toUpperCase(),
            style: const TextStyle(
              color: AppColors.black,
              fontWeight: FontWeight.w900,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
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

  Widget _buildUpdateCard(BuildContext context, Idea idea) {
    return Card(
      color: AppColors.warning.withOpacity(0.05),
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: AppColors.warning.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: idea.thumbnailUrl != null && idea.thumbnailUrl!.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  idea.thumbnailUrl!,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildPlaceholderIcon(),
                ),
              )
            : _buildPlaceholderIcon(),
        title: Row(
          children: [
            Expanded(
              child: Text(
                idea.title.isNotEmpty ? idea.title : idea.text,
                style: TextStyle(color: AppColors.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (idea.isReused) ...[
              const SizedBox(width: 8),
              _buildReusedBadge(),
            ],
          ],
        ),
        subtitle: const Text(
          'Posted > 24h ago. Update metrics?',
          style: TextStyle(color: AppColors.warning, fontSize: 12),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.warning,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Update Now',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  IdeaDetailScreen(ideaId: idea.id, showReuseButton: false),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopIdeaCard(BuildContext context, Idea idea) {
    final lastMetrics = idea.metricsHistory?.lastOrNull;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                IdeaDetailScreen(ideaId: idea.id, showReuseButton: false),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: const Alignment(-1.0, -0.4),
            end: const Alignment(1.0, 0.4),
            colors: [
              AppColors.vibrantPurple,
              AppColors.accent2,
              AppColors.vibrantBlue,
            ],
            stops: const [0.0225, 0.5205, 1.0],
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.border.withOpacity(AppColors.isDark ? 0.2 : 0.8),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Right-side illustration placeholder/Thumbnail
            Positioned(
              right: 0,
              bottom: 0,
              top: 0,
              width: MediaQuery.of(context).size.width * 0.38,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child:
                    idea.thumbnailUrl != null && idea.thumbnailUrl!.isNotEmpty
                    ? Opacity(
                        opacity: 0.5,
                        child: Image.network(
                          idea.thumbnailUrl!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.asset(
                        'assets/premium.png',
                        fit: BoxFit.contain,
                        opacity: const AlwaysStoppedAnimation(0.4),
                      ),
              ),
            ),

            // Content
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (idea.platform != null && idea.platform!.isNotEmpty)
                      _buildBadge(
                        idea.platform!,
                        AppColors.vibrantPurple.withOpacity(0.8),
                        AppColors.vibrantPink.withOpacity(0.3),
                        borderColor: AppColors.vibrantPink,
                      ),
                    if (idea.contentType != null &&
                        idea.contentType!.isNotEmpty)
                      _buildBadge(
                        idea.contentType!,
                        AppColors.accent2.withOpacity(0.8),
                        AppColors.vibrantGreen.withOpacity(0.2),
                        borderColor: AppColors.vibrantGreen,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  idea.title.isNotEmpty ? idea.title : idea.text,
                  style: TextStyle(
                    color: AppColors.isDark ? AppColors.black : AppColors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  idea.text,
                  style: TextStyle(
                    color: (AppColors.isDark ? AppColors.black : AppColors.white).withOpacity(0.8),
                    fontSize: 11,
                    height: 1.4,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.trending_up,
                      color: AppColors.vibrantGreen,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${_formatCount((lastMetrics?.views ?? 0).toDouble())} views',
                      style: TextStyle(
                        color: AppColors.isDark ? AppColors.black : AppColors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      CupertinoIcons.heart_fill,
                      color: AppColors.vibrantPink,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatCount((lastMetrics?.likes ?? 0).toDouble()),
                      style: TextStyle(
                        color: AppColors.white.withOpacity(0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      CupertinoIcons.chat_bubble_fill,
                      color: AppColors.vibrantBlue,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatCount((lastMetrics?.comments ?? 0).toDouble()),
                      style: TextStyle(
                        color: AppColors.white.withOpacity(0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Top Right Arrow
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.arrow_up_right,
                  color: AppColors.white,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(
    String label,
    Color bgColor,
    Color surfaceColor, {
    Color? borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: borderColor != null
            ? Border.all(color: borderColor, width: 1.5)
            : null,
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildReusedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Text(
        'REUSED',
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 8,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(
        CupertinoIcons.lightbulb,
        color: AppColors.primary.withOpacity(0.3),
        size: 20,
      ),
    );
  }
}
