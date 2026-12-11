import 'package:frontend/app.dart';
import 'package:frontend/widgets/navigation/adaptive_scaffold.dart';
import 'package:frontend/widgets/upload/my_tracks_list.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final GlobalKey<MyTracksListState> _tracksListKey = GlobalKey<MyTracksListState>();

  void _refreshTracks() {
    _tracksListKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authController = Provider.of<AuthController>(context);

    if (authController.isGuest) {
      return AdaptiveScaffold(
        currentIndex: 3,
        showAppBar: true,
        title: "Studio",
        body: const LoginRequiredWidget(
          message: "Login to upload your music and manage your tracks",
        ),
      );
    }
    
    final bodyContent = Column(
      children: [
        // App Bar / Top Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Studio",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _refreshTracks,
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_none),
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await _tracksListKey.currentState?.refresh();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildTabChip("Tracks", true),
                      const SizedBox(width: 12),
                      _buildTabChip("Albums", false, onTap: () {
                        Navigator.pushReplacementNamed(context, AppRoutes.albums);
                      }),
                    ],
                  ),
                  const SizedBox(height: 24),
                  UploadBanner(onUploadSuccess: _refreshTracks),
                  const SizedBox(height: 32),
                  MyTracksList(key: _tracksListKey),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    return AdaptiveScaffold(
      currentIndex: 3,
      body: bodyContent,
    );
  }

  Widget _buildTabChip(String label, bool isSelected, {VoidCallback? onTap}) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? null : Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
