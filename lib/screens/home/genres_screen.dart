import 'package:frontend/app.dart';

class GenresScreen extends StatelessWidget {
  const GenresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authController = Provider.of<AuthController>(context);

    if (authController.isGuest) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("All Stations"),
        ),
        body: const LoginRequiredWidget(
          message: "Login to browse all radio stations",
        ),
      );
    }

    final homeController = context.watch<HomeController>();
    final stations = List.from(homeController.radioStations);
    if (stations.isNotEmpty && !stations.any((s) => s['name'] == 'Other')) {
      stations.add({'id': -1, 'name': 'Other'});
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("All Stations"),
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () => homeController.loadRadioStations(),
        child: stations.isEmpty && homeController.isLoadingRadio
            ? const Padding(
                padding: EdgeInsets.all(16.0),
                child: StationSkeleton(),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: stations.length,
                itemBuilder: (context, index) {
                  final station = stations[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.stationDetails,
                        arguments: Map<String, dynamic>.from(station),
                      );
                    },
                    child: RadioCard(title: station['name'] ?? 'Unknown'),
                  );
                },
              ),
      ),
    );
  }
}
