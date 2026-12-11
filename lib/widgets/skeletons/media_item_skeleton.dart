import 'package:frontend/app.dart';
import 'package:skeletonsplus/skeletonsplus.dart';

class MediaItemSkeleton extends StatelessWidget {
  final bool hasBorder;
  final double? width;
  final double? height;

  const MediaItemSkeleton({
    super.key,
    this.hasBorder = false,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Horizontal card style
    if (width != null) {
      return Container(
        width: width,
        height: height ?? 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonAvatar(
              style: SkeletonAvatarStyle(
                width: width,
                height: width, // Square image
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 8),
            SkeletonLine(
              style: SkeletonLineStyle(
                height: 14,
                width: width! * 0.8,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 4),
            SkeletonLine(
              style: SkeletonLineStyle(
                height: 10,
                width: width! * 0.5,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      );
    }

    // List item style
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SkeletonAvatar(
            style: SkeletonAvatarStyle(
              width: 50,
              height: 50,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLine(
                  style: SkeletonLineStyle(
                    height: 16,
                    width: 150,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                SkeletonLine(
                  style: SkeletonLineStyle(
                    height: 12,
                    width: 100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
          const SkeletonAvatar(
            style: SkeletonAvatarStyle(
              width: 24,
              height: 24,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  static Widget list({int itemCount = 3, bool hasBorder = false}) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (context, index) => const SizedBox(height: 4),
      itemBuilder: (context, index) => MediaItemSkeleton(hasBorder: hasBorder),
    );
  }
}
