// ignore_for_file: annotate_overrides
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../common_widgets/app_colors.dart';
import '../../common_widgets/app_text_styles.dart';

import '../../services/idea_service.dart';
import '../../models/idea_model.dart';
import '../ideas/idea_detail_screen.dart';
import '../ideas/add_idea_screen.dart';
import '../home_screen/home_screen.dart';
import '../../common_widgets/shimmer_screens.dart';

class HomeTabScreen extends StatefulWidget {
  const HomeTabScreen({super.key});

  @override
  State<HomeTabScreen> createState() => _HomeTabScreenState();
}

class _HomeTabScreenState extends State<HomeTabScreen>
    with WidgetsBindingObserver {
  final IdeaService _ideaService = IdeaService();
  late PageController _pageController;
  int _currentPage = 0;
  int _absolutePage = 500;

  Timer? _carouselTimer;
  int _topPerformersCount = 0;
  late Stream<List<Idea>> _ideasStream;

  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.98,
      initialPage: _absolutePage,
    );
    _ideasStream = _ideaService.getIdeasStream();
    WidgetsBinding.instance.addObserver(this);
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
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Idea>>(
      stream: _ideasStream,
      builder: (context, snapshot) {
        final isLoading =
            snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData;
        final ideasList = snapshot.data ?? [];

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: _buildAppBar(),
                  ),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Top Performers',
                      style: AppTextStyles.h6.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  isLoading
                      ? const CarouselShimmer()
                      : _buildTopIdeasList(ideasList),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Performance Snapshot',
                      style: AppTextStyles.h6.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: isLoading
                        ? const StatCardShimmer()
                        : _buildSnapshotCards(ideasList),
                  ),
                  const SizedBox(height: 32),
                  if (!isLoading) _buildPerformanceUpdateSection(ideasList),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.border.withOpacity(
                            AppColors.isDark ? 0.2 : 0.8,
                          ),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black.withOpacity(
                              AppColors.isDark ? 0.2 : 0.08,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Actions",
                            style: AppTextStyles.h6.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          isLoading
                              ? Column(
                                  children: List.generate(
                                    2,
                                    (_) => const IdeaCardShimmer(),
                                  ),
                                )
                              : _buildActionsList(ideasList),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Recent Ideas',
                      style: AppTextStyles.h6.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: isLoading
                        ? Column(
                            children: List.generate(
                              3,
                              (_) => const IdeaCardShimmer(),
                            ),
                          )
                        : _buildRecentIdeasList(ideasList),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          floatingActionButton: (!isLoading && ideasList.isNotEmpty)
              ? Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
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
                    backgroundColor: AppColors.transparent,
                    elevation: 0,
                    highlightElevation: 0,
                    child: Icon(
                      CupertinoIcons.add,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                )
              : null,
        );
      },
    );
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

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Views',
            _formatCount(totalViews.toDouble()),
            CupertinoIcons.eye_fill,
            AppColors.vibrantYellow, // Neon Green from image
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Total Likes',
            _formatCount(totalLikes.toDouble()),
            CupertinoIcons.heart_fill,
            AppColors.vibrantPink, // Vibrant Pink from image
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

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        context.findAncestorStateOfType<HomeScreenState>()?.onItemTapped(3);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: (AppColors.isDark ? AppColors.white : AppColors.black)
                .withOpacity(0.08),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(AppColors.isDark ? 0.2 : 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              value.toUpperCase(),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w900,
                fontSize: 20,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsList(List<Idea> ideas) {
    final now = DateTime.now();
    final plannedItems = ideas.where((i) {
      if (i.status != IdeaStatus.planned || i.plannedDetails == null) {
        return false;
      }
      final schedule = i.plannedDetails!.scheduleDate;
      return schedule.year == now.year &&
          schedule.month == now.month &&
          schedule.day == now.day;
    }).toList();
    if (plannedItems.isEmpty) {
      return SizedBox(
        width: double.infinity,
        height: 150,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/empty-planner-illustration.png',
                width: 140,
                height: 100,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 4),
              Text(
                'All caught up for today!',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: plannedItems
          .map((idea) => _buildModernIdeaCard(context, idea, isAction: true))
          .toList(),
    );
  }

  Widget _buildAppBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                style: AppTextStyles.display.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: 32,
                ),
                children: [
                  const TextSpan(text: 'He'),
                  TextSpan(
                    text: 'l',
                    style: TextStyle(color: AppColors.primary),
                  ),
                  TextSpan(
                    text: 'l',
                    style: TextStyle(color: AppColors.primary),
                  ),
                  TextSpan(
                    text: 'o',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Nice to see you!!',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentIdeasList(List<Idea> ideas) {
    if (ideas.isEmpty) {
      return SizedBox(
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
                'No recent ideas yet.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    final recentIdeas = List<Idea>.from(ideas)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final top3 = recentIdeas.take(3).toList();

    return Column(
      children: top3
          .map((idea) => _buildModernIdeaCard(context, idea))
          .toList(),
    );
  }

  Widget _buildModernIdeaCard(
    BuildContext context,
    Idea idea, {
    bool isAction = false,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => IdeaDetailScreen(ideaId: idea.id),
          ),
        );
      },
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border.withOpacity(
                  AppColors.isDark ? 0.3 : 1.0,
                ),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withOpacity(
                    AppColors.isDark ? 0.2 : 0.1,
                  ),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Left: Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child:
                      idea.thumbnailUrl != null && idea.thumbnailUrl!.isNotEmpty
                      ? Image.network(
                          idea.thumbnailUrl!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildPlaceholderIcon(),
                        )
                      : _buildPlaceholderIcon(),
                ),
                const SizedBox(width: 16),
                // Center: Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isAction
                            ? "Post Scheduled"
                            : (idea.title.isNotEmpty ? idea.title : "New Idea"),
                        style: const TextStyle(
                          color: AppColors.vibrantPink,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        isAction ? idea.title : idea.text,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              idea.platform ?? "Platform",
                              style: TextStyle(
                                color: AppColors.textTertiary,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isAction &&
                              idea.plannedDetails?.scheduleTime != null) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Icon(
                                Icons.circle,
                                size: 4,
                                color: AppColors.textTertiary.withOpacity(0.5),
                              ),
                            ),
                            Text(
                              idea.plannedDetails!.scheduleTime!,
                              style: TextStyle(
                                color: AppColors.textTertiary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Right: View button
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'View',
                    style: TextStyle(
                      color: AppColors.isDark
                          ? AppColors.black
                          : AppColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (idea.isReused)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(8),
                    bottomLeft: Radius.circular(4),
                  ),
                  border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                ),
                child: Text(
                  'REUSED',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopIdeasList(List<Idea> ideas) {
    final postedIdeas = ideas
        .where((i) => i.status == IdeaStatus.posted)
        .toList();

    if (postedIdeas.isEmpty) {
      return GestureDetector(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/empty-top-performenrs.png',
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),
      );
    }

    final topIdeas = List<Idea>.from(postedIdeas)
      ..sort((a, b) {
        final viewsA = a.metricsHistory?.lastOrNull?.views ?? 0;
        final viewsB = b.metricsHistory?.lastOrNull?.views ?? 0;
        return viewsB.compareTo(viewsA);
      });
    final topPerformers = topIdeas.take(3).toList();
    _topPerformersCount = topPerformers.length;

    return Column(
      children: [
        SizedBox(
          height: 210, // Adjusted height for a sleeker look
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
              final idea = topPerformers[index % topPerformers.length];
              final lastMetrics = idea.metricsHistory?.lastOrNull;

              return AnimatedBuilder(
                animation: _pageController,
                builder: (context, child) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: child!,
                  );
                },
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => IdeaDetailScreen(ideaId: idea.id),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            (AppColors.isDark
                                    ? AppColors.black
                                    : AppColors.white)
                                .withOpacity(0.1),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withOpacity(
                            AppColors.isDark ? 0.3 : 0.2,
                          ),
                          blurRadius: 15,
                          offset: const Offset(0, 6),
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
                                idea.thumbnailUrl != null &&
                                    idea.thumbnailUrl!.isNotEmpty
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
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              right: 32,
                            ), // Leave space for arrow
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    if (idea.platform != null &&
                                        idea.platform!.isNotEmpty)
                                      _buildBadge(
                                        idea.platform!,
                                        AppColors.vibrantPurple.withOpacity(
                                          0.8,
                                        ),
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
                                  idea.title.isNotEmpty
                                      ? idea.title
                                      : idea.text,
                                  style: TextStyle(
                                    color: AppColors.isDark
                                        ? AppColors.black
                                        : AppColors.white,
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
                                    color:
                                        (AppColors.isDark
                                                ? AppColors.black
                                                : AppColors.white)
                                            .withOpacity(0.8),
                                    fontSize: 11,
                                    height: 1.4,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const Spacer(),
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
                                        color: AppColors.isDark
                                            ? AppColors.black
                                            : AppColors.white,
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
                                      _formatCount(
                                        (lastMetrics?.likes ?? 0).toDouble(),
                                      ),
                                      style: TextStyle(
                                        color:
                                            (AppColors.isDark
                                                    ? AppColors.black
                                                    : AppColors.white)
                                                .withOpacity(0.7),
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
                                      _formatCount(
                                        (lastMetrics?.comments ?? 0).toDouble(),
                                      ),
                                      style: TextStyle(
                                        color:
                                            (AppColors.isDark
                                                    ? AppColors.black
                                                    : AppColors.white)
                                                .withOpacity(0.7),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Pagination dots inside
                                Row(
                                  children: List.generate(
                                    topPerformers.length,
                                    (dotIndex) => Container(
                                      margin: const EdgeInsets.only(right: 6),
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _currentPage == dotIndex
                                            ? AppColors.warning
                                            : (AppColors.isDark
                                                      ? AppColors.black
                                                      : AppColors.white)
                                                  .withOpacity(0.4),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Top Right Arrow
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color:
                                  (AppColors.isDark
                                          ? AppColors.black
                                          : AppColors.white)
                                      .withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              CupertinoIcons.arrow_up_right,
                              color: AppColors.isDark
                                  ? AppColors.black
                                  : AppColors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildPerformanceUpdateSection(List<Idea> ideas) {
    final needsUpdate = ideas
        .where(
          (i) =>
              i.status == IdeaStatus.posted &&
              (i.metricsHistory?.isEmpty ?? true) &&
              !i.skipPerformanceUpdate,
        )
        .toList();

    if (needsUpdate.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Performance Update',
            style: AppTextStyles.h6.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 16),
          ...needsUpdate.map((idea) => _buildUpdateCard(idea)),
        ],
      ),
    );
  }

  Widget _buildUpdateCard(Idea idea) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(AppColors.isDark ? 0.2 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: idea.thumbnailUrl != null && idea.thumbnailUrl!.isNotEmpty
                ? Image.network(
                    idea.thumbnailUrl!,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _buildPlaceholderIcon(),
                  )
                : _buildPlaceholderIcon(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  idea.title.isNotEmpty ? idea.title : idea.text,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Update metrics?',
                  style: TextStyle(color: AppColors.warning, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => _skipUpdate(idea),
            child: Text(
              'Skip',
              style: TextStyle(
                color: AppColors.textSecondary.withOpacity(0.7),
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 4),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      IdeaDetailScreen(ideaId: idea.id, showReuseButton: false),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning.withOpacity(0.15),
              foregroundColor: AppColors.warning,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Update',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _skipUpdate(Idea idea) async {
    try {
      final updatedIdea = idea.copyWith(skipPerformanceUpdate: true);
      await _ideaService.saveIdea(updatedIdea);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Update skipped'),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      debugPrint('Error skipping update: $e');
    }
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
        style: TextStyle(
          color: AppColors.isDark ? AppColors.black : AppColors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
