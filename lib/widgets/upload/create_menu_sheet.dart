import 'package:frontend/app.dart';
import 'package:file_picker/file_picker.dart';

class CreateMenuSheet {
  static void show(BuildContext context, {VoidCallback? onUploadSuccess}) {
    final theme = Theme.of(context);
    final authController = Provider.of<AuthController>(context, listen: false);

    if (authController.isGuest) {
      LoginRequiredWidget.show(context, message: "Login to upload your music and create albums");
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                "Create",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildOption(
              context,
              icon: Icons.music_note_outlined,
              title: "Song",
              subtitle: "Upload a single track (Max 50MB)",
              onTap: () {
                Navigator.pop(context);
                final currentRoute = ModalRoute.of(context)?.settings.name;
                if (currentRoute == AppRoutes.upload) {
                  pickSong(context, onUploadSuccess: onUploadSuccess);
                } else {
                  Navigator.pushNamed(context, AppRoutes.upload);
                }
              },
            ),
            _buildOption(
              context,
              icon: Icons.album_outlined,
              title: "Album",
              subtitle: "Create a collection (Max 50MB per track)",
              onTap: () async {
                Navigator.pop(context);
                final currentRoute = ModalRoute.of(context)?.settings.name;
                if (currentRoute == AppRoutes.albums) {
                  final res = await Navigator.pushNamed(context, AppRoutes.albumForm);
                  if (res == true && onUploadSuccess != null) {
                    onUploadSuccess();
                  }
                } else {
                  final res = await Navigator.pushNamed(context, AppRoutes.albums);
                  if (res == true && onUploadSuccess != null) {
                    onUploadSuccess();
                  }
                }
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  static Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: theme.colorScheme.primary, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: theme.colorScheme.onSurface.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> pickSong(BuildContext context, {VoidCallback? onUploadSuccess, int? albumId}) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'm4a', 'ogg'],
      allowMultiple: false,
    );

    if (result != null && result.files.isNotEmpty) {
      final pickedFile = result.files.first;
      
      // Check file size limit (50MB)
      if (pickedFile.size > 50 * 1024 * 1024) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("File size exceeds 50MB limit"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (!context.mounted) return;

      final uploaded = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => UploadFormScreen(
            audioFile: result.files.first,
          ),
          settings: RouteSettings(arguments: {'album_id': albumId}),
        ),
      );

      if (uploaded == true && onUploadSuccess != null) {
        onUploadSuccess();
      }
    }
  }
}
