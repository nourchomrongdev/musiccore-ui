import 'package:frontend/app.dart';
import 'package:file_picker/file_picker.dart';
import 'package:skeletonsplus/skeletonsplus.dart';

class AlbumFormScreen extends StatefulWidget {
  const AlbumFormScreen({super.key});

  @override
  State<AlbumFormScreen> createState() => _AlbumFormScreenState();
}

class _AlbumFormScreenState extends State<AlbumFormScreen> {
  PlatformFile? _coverImage;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _artistController = TextEditingController();
  
  int? _selectedGenreId;
  Map<String, dynamic>? _existingAlbum;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UploadController>().fetchGenres();
      context.read<UploadController>().resetValidation();
    });

    _titleController.addListener(_validate);
    _artistController.addListener(_validate);
  }

  void _validate() {
    context.read<UploadController>().validateForm(
          _titleController.text,
          _selectedGenreId,
          artistName: _artistController.text,
        );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args['album'] != null && !_isEditing) {
      _existingAlbum = args['album'] as Map<String, dynamic>;
      _isEditing = true;
      _titleController.text = _existingAlbum?['title'] ?? '';
      _artistController.text = _existingAlbum?['artist_name'] ?? '';
      
      final genreIdData = _existingAlbum?['genre_id'];
      if (genreIdData != null) {
        _selectedGenreId = int.tryParse(genreIdData.toString());
      }
    }
  }

  Future<void> _handleSave() async {
    final controller = context.read<UploadController>();
    final auth = context.read<AuthController>();

    if (auth.token == null) {
      TopNotification.show(context, "Authentication required", success: false);
      return;
    }

    if (!controller.validateForm(_titleController.text, _selectedGenreId, artistName: _artistController.text)) {
      return;
    }

    final success = await controller.uploadAlbum(
      title: _titleController.text,
      artistName: _artistController.text,
      genreId: _selectedGenreId,
      coverImage: _coverImage,
      trackIds: [], // Passing empty list since tracks are managed elsewhere
      token: auth.token!,
      existingAlbum: _existingAlbum,
    );

    if (success) {
      if (!mounted) return;
      TopNotification.show(context, _isEditing ? "Album updated!" : "Album created!");
      Navigator.pop(context, true);
    } else {
      if (!mounted) return;
      TopNotification.show(context, controller.uploadError ?? "Something went wrong", success: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = context.watch<UploadController>();
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: SlidingText(text: _isEditing ? "Edit Album" : "New Album"),
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UploadCoverCard(
              onImagePicked: (file) => setState(() => _coverImage = file),
              initialImage: _coverImage,
              disabled: controller.isUploading,
              initialImageUrl: getFullImageUrl(_existingAlbum?['cover_url']?.toString()),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                "Max upload size: 50MB",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            _buildTextField("Album Title", "Enter album name", _titleController, errorText: controller.titleError),
            const SizedBox(height: 20),
            _buildTextField("Artist Name", "Artist or band name", _artistController),
            const SizedBox(height: 20),
            
            _buildGenreDropdown(),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: controller.isUploading ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: controller.isUploading
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Creating ${(controller.uploadProgress! * 100).toInt()}%",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: controller.uploadProgress,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                            minHeight: 4,
                          ),
                        ),
                      ],
                    )
                  : Text(_isEditing ? "Update Album" : "Create Album", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, {String? errorText}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: errorText != null ? BorderSide(color: theme.colorScheme.error) : BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: errorText != null ? BorderSide(color: theme.colorScheme.error) : BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: errorText != null ? theme.colorScheme.error : theme.colorScheme.primary),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText,
            style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
          ),
        ],
      ],
    );
  }

  Widget _buildGenreDropdown() {
    final theme = Theme.of(context);
    final uploadController = context.watch<UploadController>();

    // Safety check: Ensure the selected value exists in the items list to avoid Flutter crash
    int? effectiveGenreId = _selectedGenreId;
    if (effectiveGenreId != null) {
      final bool genreExists = uploadController.genres.any((g) {
        final id = int.tryParse(g['id'].toString());
        return id != null && id == effectiveGenreId;
      });
      if (!genreExists) {
        effectiveGenreId = null;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Genre (Optional)", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        if (uploadController.loadingGenres)
          SkeletonLine(
            style: SkeletonLineStyle(
              height: 56,
              width: double.infinity,
              borderRadius: BorderRadius.circular(12),
            ),
          )
        else
          DropdownButtonFormField<int>(
          value: effectiveGenreId,
          decoration: InputDecoration(
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: uploadController.genreError != null ? BorderSide(color: theme.colorScheme.error) : BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: uploadController.genreError != null ? BorderSide(color: theme.colorScheme.error) : BorderSide.none,
            ),
            hintText: 'Select a genre (Optional)',
          ),
          items: [
            const DropdownMenuItem<int>(
              value: null,
              child: Text('None (Unspecified)'),
            ),
            ...uploadController.genres.map((genre) {
              final id = int.tryParse(genre['id'].toString()) ?? -1;
              return DropdownMenuItem<int>(
                value: id, 
                child: Text(genre['name'] as String)
              );
            }).where((item) => item.value != -1),
          ],
          onChanged: (val) {
            setState(() => _selectedGenreId = val);
            _validate();
          },
        ),
        if (uploadController.genreError != null) ...[
          const SizedBox(height: 4),
          Text(
            uploadController.genreError!,
            style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
          ),
        ],
      ],
    );
  }
}
