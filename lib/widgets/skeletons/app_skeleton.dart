import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';

/// Animated Shimmer Wrapper providing a smooth shimmer effect across child skeletons
class AppSkeletonShimmer extends StatefulWidget {
  final Widget child;

  const AppSkeletonShimmer({super.key, required this.child});

  @override
  State<AppSkeletonShimmer> createState() => _AppSkeletonShimmerState();

  static Animation<double>? animationOf(BuildContext context) {
    return context
        .findAncestorStateOfType<_AppSkeletonShimmerState>()
        ?._controller;
  }
}

class _AppSkeletonShimmerState extends State<AppSkeletonShimmer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations ||
        !TickerMode.valuesOf(context).enabled) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> get animation => _controller;

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

/// Base Skeleton Box with smooth animated shimmer gradient
class SkeletonBox extends StatefulWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final ShapeBorder? shape;

  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 8,
    this.shape,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late AnimationController _localController;
  bool _useLocal = false;

  @override
  void initState() {
    super.initState();
    _localController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final parentAnimation = AppSkeletonShimmer.animationOf(context);
    final shouldAnimate =
        !MediaQuery.of(context).disableAnimations &&
            TickerMode.valuesOf(context).enabled;
    if (parentAnimation == null) {
      _useLocal = true;
      if (shouldAnimate && !_localController.isAnimating) {
        _localController.repeat();
      } else if (!shouldAnimate) {
        _localController
          ..stop()
          ..value = 0;
      }
    } else {
      _useLocal = false;
      _localController.stop();
    }
  }

  @override
  void dispose() {
    _localController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final baseColor =
        isDark ? AppColors.skeletonDark : AppColors.skeletonLight;
    final highlightColor = isDark
        ? AppColors.skeletonDarkHighlight
        : AppColors.skeletonLightHighlight;

    final parentAnimation = AppSkeletonShimmer.animationOf(context);
    final anim = _useLocal
        ? _localController
        : (parentAnimation ?? _localController);

    return AnimatedBuilder(
      animation: anim,
      builder: (context, child) {
        final value = anim.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: widget.shape != null
              ? null
              : BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  gradient: LinearGradient(
                    begin: Alignment(-1.0 + (value * 3.0), -0.3),
                    end: Alignment(1.0 + (value * 3.0), 0.3),
                    colors: [
                      baseColor,
                      highlightColor,
                      baseColor,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
          child: widget.shape != null
              ? Container(
                  decoration: ShapeDecoration(
                    shape: widget.shape!,
                    gradient: LinearGradient(
                      begin: Alignment(-1.0 + (value * 3.0), -0.3),
                      end: Alignment(1.0 + (value * 3.0), 0.3),
                      colors: [
                        baseColor,
                        highlightColor,
                        baseColor,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}

/// Skeleton Text Line
class SkeletonText extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonText({
    super.key,
    required this.width,
    this.height = 14,
    this.borderRadius = 4,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(
      width: width,
      height: height,
      borderRadius: borderRadius,
    );
  }
}

/// Skeleton Circle (Avatar / Button)
class SkeletonCircle extends StatelessWidget {
  final double radius;

  const SkeletonCircle({
    super.key,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(
      width: radius * 2,
      height: radius * 2,
      shape: const CircleBorder(),
    );
  }
}

/// Skeleton Artwork (Square)
class SkeletonArtwork extends StatelessWidget {
  final double size;
  final double borderRadius;

  const SkeletonArtwork({
    super.key,
    this.size = 150,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(
      width: size,
      height: size,
      borderRadius: borderRadius,
    );
  }
}

/// Skeleton Music Card (Horizontal Slider item)
class SkeletonMusicCard extends StatelessWidget {
  final double width;

  const SkeletonMusicCard({
    super.key,
    this.width = 150,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonArtwork(size: width, borderRadius: 12),
          const SizedBox(height: 8),
          SkeletonText(width: width * 0.85, height: 14),
          const SizedBox(height: 4),
          SkeletonText(width: width * 0.55, height: 11),
        ],
      ),
    );
  }
}

/// Skeleton Track Row (Vertical List Item)
class SkeletonTrackRow extends StatelessWidget {
  const SkeletonTrackRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const SkeletonBox(width: 48, height: 48, borderRadius: 8),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SkeletonText(width: 160, height: 15),
                SizedBox(height: 6),
                SkeletonText(width: 100, height: 12),
              ],
            ),
          ),
          const SkeletonCircle(radius: 12),
        ],
      ),
    );
  }

  static Widget list({int itemCount = 5}) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (context, index) => const SizedBox(height: 4),
      itemBuilder: (context, index) => const SkeletonTrackRow(),
    );
  }
}

/// Skeleton Station Card (Radio Grid item)
class SkeletonStationCard extends StatelessWidget {
  const SkeletonStationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: const [
          SkeletonBox(width: 36, height: 36, borderRadius: 8),
          SizedBox(width: 10),
          Expanded(child: SkeletonText(width: double.infinity, height: 14)),
        ],
      ),
    );
  }
}

/// Skeleton Home Page
class SkeletonHomePage extends StatelessWidget {
  const SkeletonHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeletonShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting Line
            const SkeletonText(width: 220, height: 26, borderRadius: 6),
            const SizedBox(height: 16),
            
            // Top Chips Row
            Row(
              children: const [
                SkeletonCircle(radius: 20),
                SizedBox(width: 12),
                SkeletonBox(width: 60, height: 34, borderRadius: 20),
                SizedBox(width: 8),
                SkeletonBox(width: 80, height: 34, borderRadius: 20),
                SizedBox(width: 8),
                SkeletonBox(width: 70, height: 34, borderRadius: 20),
              ],
            ),
            const SizedBox(height: 24),

            // Radio Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                SkeletonText(width: 160, height: 20),
                SkeletonText(width: 60, height: 14),
              ],
            ),
            const SizedBox(height: 15),

            // Radio Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 3.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: List.generate(4, (_) => const SkeletonStationCard()),
            ),
            const SizedBox(height: 25),

            // New Releases Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                SkeletonText(width: 140, height: 20),
                SkeletonText(width: 60, height: 14),
              ],
            ),
            const SizedBox(height: 15),

            // Horizontal Media Row
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 4,
                itemBuilder: (context, index) => const Padding(
                  padding: EdgeInsets.only(right: 12.0),
                  child: SkeletonMusicCard(width: 150),
                ),
              ),
            ),
            const SizedBox(height: 25),

            // Recent Albums Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                SkeletonText(width: 150, height: 20),
                SkeletonText(width: 60, height: 14),
              ],
            ),
            const SizedBox(height: 15),

            // Horizontal Albums Row
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 4,
                itemBuilder: (context, index) => const Padding(
                  padding: EdgeInsets.only(right: 12.0),
                  child: SkeletonMusicCard(width: 150),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton Search Page
class SkeletonSearchPage extends StatelessWidget {
  const SkeletonSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeletonShimmer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: double.infinity, height: 50, borderRadius: 16),
            const SizedBox(height: 24),
            const SkeletonText(width: 160, height: 20),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const [
                SkeletonBox(width: 90, height: 32, borderRadius: 20),
                SkeletonBox(width: 110, height: 32, borderRadius: 20),
                SkeletonBox(width: 80, height: 32, borderRadius: 20),
                SkeletonBox(width: 120, height: 32, borderRadius: 20),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(child: SkeletonTrackRow.list(itemCount: 5)),
          ],
        ),
      ),
    );
  }
}

/// Skeleton Profile Page
class SkeletonProfilePage extends StatelessWidget {
  const SkeletonProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeletonShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SkeletonCircle(radius: 20),
                  SizedBox(width: 12),
                  SkeletonCircle(radius: 20),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const SkeletonCircle(radius: 50),
            const SizedBox(height: 16),
            const SkeletonText(width: 140, height: 22),
            const SizedBox(height: 8),
            const SkeletonText(width: 180, height: 14),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                Column(children: [SkeletonText(width: 30, height: 20), SizedBox(height: 4), SkeletonText(width: 50, height: 12)]),
                Column(children: [SkeletonText(width: 30, height: 20), SizedBox(height: 4), SkeletonText(width: 60, height: 12)]),
                Column(children: [SkeletonText(width: 30, height: 20), SizedBox(height: 4), SkeletonText(width: 60, height: 12)]),
              ],
            ),
            const SizedBox(height: 32),
            const Align(
              alignment: Alignment.centerLeft,
              child: SkeletonText(width: 120, height: 22),
            ),
            const SizedBox(height: 16),
            SkeletonTrackRow.list(itemCount: 4),
          ],
        ),
      ),
    );
  }
}

/// Skeleton Full Player Screen
class SkeletonPlayerPage extends StatelessWidget {
  const SkeletonPlayerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeletonShimmer(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  SkeletonCircle(radius: 18),
                  Column(
                    children: [
                      SkeletonText(width: 100, height: 10),
                      SizedBox(height: 4),
                      SkeletonText(width: 120, height: 14),
                    ],
                  ),
                  SkeletonCircle(radius: 18),
                ],
              ),
              const SizedBox(height: 24),

              // Square Artwork
              const AspectRatio(
                aspectRatio: 1.0,
                child: SkeletonBox(width: double.infinity, height: double.infinity, borderRadius: 24),
              ),
              const SizedBox(height: 32),

              // Title and Favorite Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonText(width: 200, height: 22),
                      SizedBox(height: 6),
                      SkeletonText(width: 130, height: 15),
                    ],
                  ),
                  SkeletonCircle(radius: 20),
                ],
              ),
              const SizedBox(height: 24),

              // Progress Bar
              const SkeletonBox(width: double.infinity, height: 6, borderRadius: 3),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  SkeletonText(width: 35, height: 12),
                  SkeletonText(width: 35, height: 12),
                ],
              ),
              const SizedBox(height: 24),

              // Playback Controls Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  SkeletonCircle(radius: 18),
                  SkeletonCircle(radius: 24),
                  SkeletonCircle(radius: 36),
                  SkeletonCircle(radius: 24),
                  SkeletonCircle(radius: 18),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Skeleton Mini Player
class SkeletonMiniPlayer extends StatelessWidget {
  const SkeletonMiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeletonShimmer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: const [
              SkeletonBox(width: 48, height: 48, borderRadius: 10),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SkeletonText(width: 140, height: 14),
                    SizedBox(height: 4),
                    SkeletonText(width: 90, height: 11),
                  ],
                ),
              ),
              SkeletonCircle(radius: 18),
              SizedBox(width: 8),
              SkeletonCircle(radius: 16),
            ],
          ),
        ),
      ),
    );
  }
}
