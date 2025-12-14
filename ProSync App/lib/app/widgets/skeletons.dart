import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class Skeleton extends StatelessWidget {
  final double? height;
  final double? width;
  final double borderRadius;

  const Skeleton({
    super.key,
    this.height,
    this.width,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    // Determine colors based on theme
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDark ? Colors.grey[700]! : Colors.grey[100]!;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class QuestSkeleton extends StatelessWidget {
  const QuestSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Skeleton(
                  width: 24, height: 24, borderRadius: 12), // Checkbox/Icon
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Skeleton(width: 60, height: 10), // Priority label
                    const SizedBox(height: 8),
                    const Skeleton(
                        width: double.infinity, height: 16), // Title line 1
                    const SizedBox(height: 4),
                    const Skeleton(width: 150, height: 16), // Title line 2
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Skeleton(width: 60, height: 24), // Tag 1
              const SizedBox(width: 8),
              const Skeleton(width: 80, height: 24), // Tag 2
            ],
          )
        ],
      ),
    );
  }
}

class SquadSkeleton extends StatelessWidget {
  const SquadSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Skeleton(width: 120, height: 24), // Squad Name
              const Skeleton(
                  width: 60, height: 20, borderRadius: 12), // Level Badge
            ],
          ),
          const SizedBox(height: 16),
          const Skeleton(width: 80, height: 12), // "Members" label
          const SizedBox(height: 8),
          Row(
            children: List.generate(
              4,
              (index) => const Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: Skeleton(
                    width: 40, height: 40, borderRadius: 20), // Avatars
              ),
            ),
          )
        ],
      ),
    );
  }
}

class ProfileHeaderSkeleton extends StatelessWidget {
  const ProfileHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Skeleton(width: 100, height: 100, borderRadius: 50), // Avatar
        const SizedBox(height: 16),
        const Skeleton(width: 150, height: 24), // Name
        const SizedBox(height: 8),
        const Skeleton(width: 200, height: 14), // Subtitle
      ],
    );
  }
}
