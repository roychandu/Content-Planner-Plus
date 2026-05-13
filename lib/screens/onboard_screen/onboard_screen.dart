import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:content_planner_plus/common_widgets/app_colors.dart';
import 'package:content_planner_plus/common_widgets/app_text_styles.dart';
import 'package:content_planner_plus/services/app_flow_service.dart';

class OnboardScreen extends StatefulWidget {
  const OnboardScreen({super.key});

  @override
  State<OnboardScreen> createState() => _OnboardScreenState();
}

class _OnboardScreenState extends State<OnboardScreen> {
  final PageController _pageController = PageController();
  final AppFlowService _appFlowService = AppFlowService();
  int _currentPage = 0;

  final List<OnboardData> _onboardPages = [
    OnboardData(
      imagePath: 'assets/onboard01.png',
      title: 'Never Lose a Good Idea',
      description:
          'Save content ideas the moment they come to you — in one simple, organized space',
      buttonText: 'Next',
    ),
    OnboardData(
      imagePath: 'assets/onboard02.png',
      title: 'Organize Without the Overhead',
      description:
          'Keep ideas sorted by platform and format, and plan content at your own pace',
      buttonText: 'Next',
    ),
    OnboardData(
      imagePath: 'assets/onboard03.png',
      title: 'Focus on What Actually Works',
      description:
          'Track how your ideas perform over time and reuse the ones worth repeating',
      buttonText: 'Get Started',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() async {
    if (_currentPage < _onboardPages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      await _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    await _appFlowService.markIntroAsSeen();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Header (Skip button)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _completeOnboarding,
                      child: Text(
                        'Skip',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Indicators (Moved to top area)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _onboardPages.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentPage == index ? 40 : 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? AppColors
                                .occupied // Purple from design system
                          : AppColors.textTertiary.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),

              // Page Content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const ClampingScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: _onboardPages.length,
                  itemBuilder: (context, index) {
                    return _buildPageContent(_onboardPages[index]);
                  },
                ),
              ),

              // Navigation Button
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                child: Container(
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: AppColors.cat1Gradient,
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: AppColors.isDark ? AppColors.black : AppColors.white,
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      _onboardPages[_currentPage].buttonText,
                      style: AppTextStyles.h6.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.isDark ? AppColors.black : AppColors.white,
                        fontSize: 18,
                      ),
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

  Widget _buildPageContent(OnboardData data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Spacer(flex: 1),
          // Illustration
          if (data.imagePath != null)
            Image.asset(
              data.imagePath!,
              height: MediaQuery.of(context).size.height * 0.4,
              fit: BoxFit.contain,
            ),
          const Spacer(flex: 1),
          // Title
          Text(
            data.title,
            style: AppTextStyles.display.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 28,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          // Description
          Text(
            data.description,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
              fontSize: 18,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(flex: 1),
        ],
      ),
    );
  }
}

class OnboardData {
  final String? imagePath;
  final IconData? icon;
  final String title;
  final String? highlightedTitle;
  final String description;
  final String buttonText;

  final List<FeatureItem>? features;

  OnboardData({
    this.imagePath,
    this.icon,
    required this.title,
    this.highlightedTitle,
    required this.description,
    required this.buttonText,

    this.features,
  });
}

class FeatureItem {
  final IconData icon;
  final String title;
  final String subtitle;

  FeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}
