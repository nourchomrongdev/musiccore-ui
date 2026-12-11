import 'dart:io';
import 'package:frontend/app.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_cropper/image_cropper.dart';

class UploadCoverCard extends StatefulWidget {
  final Function(PlatformFile?) onImagePicked;
  final PlatformFile? initialImage;
  final String? initialImageUrl;
  final bool disabled;

  const UploadCoverCard({
    super.key,
    required this.onImagePicked,
    this.initialImage,
    this.initialImageUrl,
    this.disabled = false,
  });

  @override
  State<UploadCoverCard> createState() => _UploadCoverCardState();
}

class _UploadCoverCardState extends State<UploadCoverCard> {
  PlatformFile? _pickedImage;

  @override
  void initState() {
    super.initState();
    _pickedImage = widget.initialImage;
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        PlatformFile file = result.files.first;
        print("Picked image: ${file.name}, path: ${file.path}, size: ${file.size}");

        // If running on mobile with a file path, attempt to crop
        if (!kIsWeb && file.path != null) {
          print("Opening cropper for: ${file.path}");
          try {
            final cropped = await ImageCropper().cropImage(
              sourcePath: file.path!,
              uiSettings: [
                AndroidUiSettings(
                  toolbarTitle: 'Crop Cover',
                  toolbarColor: Theme.of(context).colorScheme.primary,
                  toolbarWidgetColor: Colors.white,
                  initAspectRatio: CropAspectRatioPreset.square,
                  lockAspectRatio: true,
                  aspectRatioPresets: [
                    CropAspectRatioPreset.square,
                  ],
                ),
                IOSUiSettings(
                  title: 'Crop Cover',
                  aspectRatioPresets: [
                    CropAspectRatioPreset.square,
                  ],
                ),
              ],
            );

            if (cropped != null) {
              print("Cropped successfully: ${cropped.path}");
              final f = File(cropped.path);
              final name = cropped.path.split(Platform.pathSeparator).last;
              final pf = PlatformFile(
                name: name,
                path: cropped.path,
                size: f.lengthSync(),
                bytes: await f.readAsBytes(), // Load bytes so it shows on Web/Mobile consistently
              );
              setState(() => _pickedImage = pf);
              widget.onImagePicked(_pickedImage);
              return;
            } else {
              print("Cropping cancelled by user");
            }
          } catch (e) {
            print("Error during cropping: $e");

          }
        }

        setState(() {
          _pickedImage = file;
        });
        widget.onImagePicked(_pickedImage);
      }
    } catch (e) {
      print("Error picking image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    DecorationImage? decorationImage;
    if (_pickedImage != null) {
      final imageProvider = kIsWeb || _pickedImage!.bytes != null
          ? MemoryImage(_pickedImage!.bytes!)
          : FileImage(File(_pickedImage!.path!)) as ImageProvider;
      
      decorationImage = DecorationImage(
        image: imageProvider,
        fit: BoxFit.cover,
      );
    } else if (widget.initialImageUrl != null) {
      decorationImage = DecorationImage(
        image: NetworkImage(widget.initialImageUrl!),
        fit: BoxFit.cover,
      );
    }

    return GestureDetector(
      onTap: widget.disabled ? null : _pickImage,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: theme.colorScheme.primary.withOpacity(0.2),
            style: BorderStyle.solid,
            width: 1,
          ),
          image: decorationImage,
        ),
        child: _pickedImage == null && widget.initialImageUrl == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 40,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Upload Cover Art",
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Recommended: 1000 x 1000 px",
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              )
            : Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(16),
                alignment: Alignment.bottomLeft,
                child: const Text(
                  "Tap to change cover",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
      ),
    );
  }
}
