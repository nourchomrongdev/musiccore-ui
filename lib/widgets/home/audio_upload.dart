import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:frontend/app.dart';

class AudioUploadWidget extends StatefulWidget {
  final String apiBaseUrl; 

  const AudioUploadWidget({super.key, required this.apiBaseUrl});

  @override
  State<AudioUploadWidget> createState() => _AudioUploadWidgetState();
}

class _AudioUploadWidgetState extends State<AudioUploadWidget> {
  File? _file;
  Uint8List? _fileBytes;
  String? _fileName;
  double _progress = 0.0;
  bool _uploading = false;
  String? _message;
  final TextEditingController _titleController = TextEditingController();

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'm4a', 'ogg'],
    );
    if (result == null) return;
    final picked = result.files.single;
    setState(() {
      _message = null;
      _progress = 0.0;
      if (picked.path != null) {
        _file = File(picked.path!);
        _fileBytes = null;
        _fileName = null;
      } else if (picked.bytes != null) {
        _file = null;
        _fileBytes = picked.bytes;
        _fileName = picked.name;
      }
    });
  }

  Future<void> _upload() async {
    if (_file == null && _fileBytes == null) return;
    
    // Check file size (50MB)
    final int fileSize = _file != null ? _file!.lengthSync() : (_fileBytes?.length ?? 0);
    if (fileSize > 50 * 1024 * 1024) {
      setState(() => _message = 'File size exceeds 50MB limit');
      return;
    }

    if (_titleController.text.trim().isEmpty) {
      setState(() => _message = 'Please enter a title');
      return;
    }

    final authController = Provider.of<AuthController>(context, listen: false);
    if (authController.token == null) {
      setState(() => _message = 'Please login before uploading');
      return;
    }

    setState(() {
      _uploading = true;
      _progress = 0.0;
      _message = null;
    });

    print("--- Simple Audio Upload Started ---");
    print("API URL: ${widget.apiBaseUrl}/tracks/upload");

    try {
      final dio = ApiClient.createDio(token: authController.token);
      final fileName = _file != null
          ? _file!.path.split(Platform.pathSeparator).last
          : (_fileName ?? 'audio_file');
      MultipartFile multipart;
      if (_file != null) {
        multipart = await MultipartFile.fromFile(_file!.path, filename: fileName);
      } else if (_fileBytes != null) {
        multipart = await MultipartFile.fromBytes(_fileBytes!, filename: fileName);
      } else {
        throw Exception('No file selected');
      }

      final formData = FormData.fromMap({
        'title': _titleController.text.trim(),
        'file': multipart,
      });

      final response = await dio.post(
        '${widget.apiBaseUrl}/tracks/upload',
        data: formData,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer ${authController.token}',
          },
        ),
        onSendProgress: (sent, total) {
          if (total > 0) {
            final progress = (sent / total * 100).toStringAsFixed(1);
            print("Upload progress: $progress%");
            setState(() {
              _progress = sent / total;
            });
          }
        },
      );

      print("Response status: ${response.statusCode}");
      print("Response data: ${response.data}");

      final responseData = response.data;
      final uploadConfirmed = responseData is Map &&
          responseData['success'] == true &&
          responseData['track'] is Map;

      if ((response.statusCode == 201 || response.statusCode == 200) &&
          uploadConfirmed) {
        setState(() => _message = 'Upload successful');
      } else {
        print("Upload failed: ${response.statusCode}");
        print("Error response: ${response.data}");
        setState(
          () => _message = 'Upload failed: saved track was not confirmed',
        );
      }
    } catch (e) {
      print("--- Simple Audio Upload Error ---");
      if (e is DioException) {
        print("Dio error: ${e.response?.data ?? e.message}");
      } else {
        print("Error: $e");
      }
      setState(() => _message = 'Upload error: $e');
    } finally {
      print("--- Simple Audio Upload Finished ---");
      setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(labelText: 'Title'),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _uploading ? null : _pickFile,
              icon: const Icon(Icons.attach_file),
              label: const Text('Select audio'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _file != null
                    ? _file!.path.split(Platform.pathSeparator).last
                    : (_fileName ?? 'No file selected (Max 50MB)'),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: ((_file == null && _fileBytes == null) || _uploading) ? null : _upload,
          child: _uploading ? const Text('Uploading...') : const Text('Upload'),
        ),
        const SizedBox(height: 12),
        if (_uploading) LinearProgressIndicator(value: _progress),
        if (_message != null) ...[
          const SizedBox(height: 8),
          Text(_message!),
        ],
      ],
    );
  }
}
