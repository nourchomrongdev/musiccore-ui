import 'package:frontend/app.dart';
import 'package:file_picker/file_picker.dart';

class UploadFormScreen extends StatefulWidget {
  final PlatformFile? audioFile;

  const UploadFormScreen({super.key, this.audioFile});

  @override
  State<UploadFormScreen> createState() => _UploadFormScreenState();
}

class _UploadFormScreenState extends State<UploadFormScreen> {
  PlatformFile? _coverImage;
  
  // Form controllers
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _artistController = TextEditingController();
  
  int? _selectedGenreId;
  int? _selectedAlbumId;
  bool _isAlbumLocked = false;
  Map<String, dynamic>? _existingTrack;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.audioFile != null) {
      _titleController.text = widget.audioFile!.name.split('.').first;
    }
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthController>();
      context.read<UploadController>().fetchGenres();
      if (auth.token != null) {
        context.read<UploadController>().fetchMyAlbums(auth.token!);
      }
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
    if (args is Map && args['track'] != null && !_isEditing) {
      _existingTrack = args['track'] as Map<String, dynamic>;
      _isEditing = true;
      
      // Prevent validation from notifying listeners during build
      _titleController.removeListener(_validate);
      _artistController.removeListener(_validate);
      
      _titleController.text = _existingTrack?['title'] ?? '';
      _artistController.text = _existingTrack?['artist_name'] ?? '';
      
      _titleController.addListener(_validate);
      _artistController.addListener(_validate);
      
      // Handle both direct album_id and nested album object
      final albumIdData = _existingTrack?['album_id'];
      final albumData = _existingTrack?['album'];
      
      if (albumIdData != null) {
        _selectedAlbumId = int.tryParse(albumIdData.toString());
      } else if (albumData is Map) {
        _selectedAlbumId = int.tryParse(albumData['id'].toString());
      }

      final genreIdData = _existingTrack?['genre_id'];
      if (genreIdData != null) {
        _selectedGenreId = int.tryParse(genreIdData.toString());
      }
    } else if (args is Map && args['album_id'] != null && !_isEditing) {
      _selectedAlbumId = int.tryParse(args['album_id'].toString());
      _isAlbumLocked = true;
    }
  }

  Future<void> _handleUpload() async {
    final controller = context.read<UploadController>();
    final auth = context.read<AuthController>();

    if (auth.token == null) {
      TopNotification.show(context, "Authentication required", success: false);
      return;
    }

    if (!controller.validateForm(_titleController.text, _selectedGenreId, artistName: _artistController.text)) {
      return;
    }

    String? selectedAlbumName;
    if (_selectedAlbumId != null) {
      final albums = controller.myAlbums;
      final album = albums.firstWhere((a) => a['id'] == _selectedAlbumId, orElse: () => {});
      selectedAlbumName = album['title'];
    }

    final success = await controller.uploadTrack(
      title: _titleController.text,
      artistName: _artistController.text,
      albumId: _selectedAlbumId,
      albumName: selectedAlbumName,
      genreId: _selectedGenreId,
      audioFile: widget.audioFile,
      coverImage: _coverImage,
      token: auth.token!,
      existingTrack: _existingTrack,
    );

    if (success) {
      if (!mounted) return;
      TopNotification.show(context, _isEditing ? "Track updated!" : "Track published!");
      Navigator.pop(context, true);
    } else {
      if (!mounted) return;
      TopNotification.show(context, controller.uploadError ?? "Something went wrong", success: false);
    }
  }

  Future<bool> _onWillPop() async {
    final controller = context.read<UploadController>();
    if (controller.isUploading) {
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Upload in progress'),
          content: const Text('An upload is in progress. Are you sure you want to cancel?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
            TextButton(
                onPressed: () {
                  controller.cancelUpload();
                  Navigator.pop(context, true);
                },
                child: const Text('Yes')),
          ],
        ),
      );
      return leave == true;
    }

    bool hasChanges = false;
    if (_isEditing) {
      hasChanges = _titleController.text != (_existingTrack?['title'] ?? '') ||
          _artistController.text != (_existingTrack?['artist_name'] ?? '') ||
          _selectedAlbumId != (_existingTrack?['album_id']) ||
          _selectedGenreId != (_existingTrack?['genre_id']) ||
          _coverImage != null;
    } else {
      String defaultTitle = widget.audioFile != null ? widget.audioFile!.name.split('.').first : '';
      hasChanges = _titleController.text != defaultTitle ||
          _artistController.text.isNotEmpty ||
          _selectedAlbumId != null ||
          _selectedGenreId != null ||
          _coverImage != null;
    }

    if (hasChanges) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text('You have unsaved changes. Discard and go back?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Discard')),
          ],
        ),
      );
      return discard == true;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = context.watch<UploadController>();
    
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const SlidingText(text: "Track Details"),
          backgroundColor: Colors.transparent,
          foregroundColor: theme.colorScheme.onSurface,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () async {
              final ok = await _onWillPop();
              if (ok && Navigator.canPop(context)) Navigator.pop(context);
            },
          ),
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
                initialImageUrl: getFullImageUrl(_existingTrack?['cover_url']?.toString()),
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
              
              if (widget.audioFile != null) ...[
                UploadAudioCard(
                  file: widget.audioFile,
                  progress: controller.uploadProgress,
                  disabled: controller.isUploading,
                ),
                const SizedBox(height: 32),
              ],
              
              SlidingText(
                text: "Track Information",
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              _buildTextField("Track Title", "Enter track name", _titleController, errorText: controller.titleError, readOnly: controller.isUploading, maxLength: 30),
              const SizedBox(height: 20),
              _buildTextField("Artist Name", "Original artist or your name", _artistController, readOnly: controller.isUploading),
              const SizedBox(height: 20),
              _buildAlbumDropdown(),
              const SizedBox(height: 20),
              _buildGenreDropdown(),
              const SizedBox(height: 32),
              
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: controller.isUploading ? null : _handleUpload,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: controller.isUploading
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Uploading ${(controller.uploadProgress! * 100).toInt()}%",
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
                    : const Text("Publish Track", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, {String? errorText, bool readOnly = false, int? maxLength}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: readOnly,
          maxLength: maxLength,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: errorText != null
                  ? BorderSide(color: theme.colorScheme.error)
                  : BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText,
            style: TextStyle(
              color: theme.colorScheme.error,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAlbumDropdown() {
    final theme = Theme.of(context);
    final uploadController = context.watch<UploadController>();

    // Safety check: Ensure the selected value exists in the items list to avoid Flutter crash
    int? effectiveAlbumId = _selectedAlbumId;
    if (effectiveAlbumId != null) {
      final bool albumExists = uploadController.myAlbums.any((a) {
        final id = int.tryParse(a['id'].toString());
        return id != null && id == effectiveAlbumId;
      });
      if (!albumExists) {
        effectiveAlbumId = null;
      }
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Album (Optional)", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        if (uploadController.loadingAlbums)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (uploadController.albumsError != null &&
            uploadController.myAlbums.isEmpty)
          Row(
            children: [
              Expanded(
                child: Text(
                  uploadController.albumsError!,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              TextButton(
                onPressed: () {
                  final token = context.read<AuthController>().token;
                  if (token != null) {
                    uploadController.fetchMyAlbums(token);
                  }
                },
                child: Text(context.tr('retry', fallback: 'Retry')),
              ),
            ],
          )
        else
          DropdownButtonFormField<int>(
            value: effectiveAlbumId,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              hintText: 'Select an album',
            ),
            items: [
              const DropdownMenuItem<int>(
                value: null,
                child: Text('None (Single)'),
              ),
              ...uploadController.myAlbums.map((album) {
                final id = int.tryParse(album['id'].toString()) ?? -1;
                return DropdownMenuItem<int>(
                  value: id,
                  child: Text(album['title'] ?? 'Untitled'),
                );
              }).where((item) => item.value != -1),
            ],
            onChanged: (uploadController.isUploading || _isAlbumLocked)
                ? null
                : (val) => setState(() => _selectedAlbumId = val),
          ),
        if (uploadController.albumsError != null &&
            uploadController.myAlbums.isNotEmpty)
          TextButton(
            onPressed: () {
              final token = context.read<AuthController>().token;
              if (token != null) {
                uploadController.fetchMyAlbums(token);
              }
            },
            child: Text(context.tr('retry', fallback: 'Retry')),
          ),
      ],
    );
  }

  Widget _buildGenreDropdown() {
    final theme = Theme.of(context);
    final uploadController = context.watch<UploadController>();
    
    // Safety check for genre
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
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          DropdownButtonFormField<int>(
            value: effectiveGenreId,
            decoration: InputDecoration(
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: uploadController.genreError != null
                    ? BorderSide(color: theme.colorScheme.error)
                    : BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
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
                  child: Text(genre['name'] as String),
                );
              }).where((item) => item.value != -1),
            ],
            onChanged: uploadController.isUploading
                ? null
                : (val) {
                    setState(() => _selectedGenreId = val);
                    uploadController.validateForm(_titleController.text, val);
                  },
          ),
        if (uploadController.genreError != null) ...[
          const SizedBox(height: 4),
          Text(
            uploadController.genreError!,
            style: TextStyle(
              color: theme.colorScheme.error,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}
