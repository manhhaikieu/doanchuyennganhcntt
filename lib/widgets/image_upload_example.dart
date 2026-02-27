import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/media_service.dart';

/// Example widget demonstrating how to pick an image, upload to Cloudinary,
/// and save the returned URL to Firestore.
class ImageUploadExample extends StatefulWidget {
  const ImageUploadExample({super.key});

  @override
  State<ImageUploadExample> createState() => _ImageUploadExampleState();
}

class _ImageUploadExampleState extends State<ImageUploadExample> {
  final _picker = ImagePicker();
  final _mediaService = MediaService();
  final _firestore = FirebaseFirestore.instance;

  File? _selectedImage;
  String? _uploadedUrl;
  bool _uploading = false;
  String? _error;

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _uploadedUrl = null;
          _error = null;
        });
      }
    } catch (e) {
      setState(() => _error = 'Lỗi chọn ảnh: $e');
    }
  }

  Future<void> _uploadAndSaveToFirestore() async {
    if (_selectedImage == null) return;

    setState(() {
      _uploading = true;
      _error = null;
    });

    try {
      // 1. Upload to Cloudinary via server
      final result = await _mediaService.uploadImage(_selectedImage!);
      final url = result['url'] as String;

      // 2. Save URL to Firestore (example: create a document in 'images' collection)
      final docRef = await _firestore.collection('images').add({
        'url': url,
        'public_id': result['public_id'],
        'width': result['width'],
        'height': result['height'],
        'format': result['format'],
        'uploaded_at': FieldValue.serverTimestamp(),
      });

      setState(() {
        _uploadedUrl = url;
        _uploading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload thành công! Doc ID: ${docRef.id}')),
        );
      }
    } catch (e) {
      setState(() {
        _error = 'Lỗi upload: $e';
        _uploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ví dụ upload ảnh Cloudinary')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_selectedImage != null)
              Image.file(_selectedImage!, height: 200, fit: BoxFit.cover),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _uploading ? null : _pickImage,
              icon: const Icon(Icons.photo_library),
              label: const Text('Chọn ảnh từ thư viện'),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: (_selectedImage != null && !_uploading)
                  ? _uploadAndSaveToFirestore
                  : null,
              icon: _uploading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload),
              label: Text(
                _uploading ? 'Đang upload...' : 'Upload và lưu vào Firestore',
              ),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (_uploadedUrl != null)
              Column(
                children: [
                  const Text(
                    'URL đã upload:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SelectableText(
                    _uploadedUrl!,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Image.network(_uploadedUrl!, height: 150, fit: BoxFit.cover),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
