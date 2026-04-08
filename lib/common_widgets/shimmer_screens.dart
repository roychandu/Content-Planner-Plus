import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'app_colors.dart';

class ShimmerPlaceholder extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerPlaceholder({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.cardBackground,
      highlightColor: AppColors.surface,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class StatCardShimmer extends StatelessWidget {
  const StatCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: const ShimmerPlaceholder(width: double.infinity, height: 100),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: const ShimmerPlaceholder(width: double.infinity, height: 100),
        ),
      ],
    );
  }
}

class CarouselShimmer extends StatelessWidget {
  const CarouselShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ShimmerPlaceholder(
          width: double.infinity,
          height: 190,
          borderRadius: 16,
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
            (index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class IdeaCardShimmer extends StatelessWidget {
  const IdeaCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Status Badge
          const ShimmerPlaceholder(width: 80, height: 20, borderRadius: 8),
          const SizedBox(height: 12),

          // Content: Image + Title
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ShimmerPlaceholder(width: 60, height: 60, borderRadius: 8),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ShimmerPlaceholder(
                      width: double.infinity,
                      height: 16,
                    ),
                    const SizedBox(height: 8),
                    const ShimmerPlaceholder(width: 150, height: 16),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Tags
          Row(
            children: [
              const ShimmerPlaceholder(width: 50, height: 18, borderRadius: 4),
              const SizedBox(width: 8),
              const ShimmerPlaceholder(width: 70, height: 18, borderRadius: 4),
            ],
          ),
          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: const ShimmerPlaceholder(
                  width: double.infinity,
                  height: 36,
                  borderRadius: 8,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: const ShimmerPlaceholder(
                  width: double.infinity,
                  height: 36,
                  borderRadius: 8,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ChartShimmer extends StatelessWidget {
  const ChartShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerPlaceholder(width: double.infinity, height: 250);
  }
}

class PlannedIdeaCardShimmer extends StatelessWidget {
  const PlannedIdeaCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // Image placeholder
          Padding(
            padding: const EdgeInsets.all(8),
            child: ShimmerPlaceholder(
              width: double.infinity,
              height: 100,
              borderRadius: 8,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                const ShimmerPlaceholder(width: 120, height: 16),
                const SizedBox(height: 8),
                const ShimmerPlaceholder(width: 100, height: 12),
                const SizedBox(height: 12),
                const ShimmerPlaceholder(width: 60, height: 14),
                const SizedBox(height: 12),
                // Button placeholder
                const ShimmerPlaceholder(
                  width: 100,
                  height: 32,
                  borderRadius: 12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SectionHeaderShimmer extends StatelessWidget {
  const SectionHeaderShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerPlaceholder(width: 150, height: 24);
  }
}
