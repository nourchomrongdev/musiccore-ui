import 'package:frontend/app.dart';

class StationSkeleton extends StatelessWidget {
  const StationSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final columns = ResponsiveLayout.getGridColumnCount(
      context,
      mobile: 2,
      tablet: 3,
      desktop: 4,
    );

    return AppSkeletonShimmer(
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: columns,
        childAspectRatio: 3.2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: List.generate(
          6,
          (index) => const SkeletonStationCard(),
        ),
      ),
    );
  }
}
