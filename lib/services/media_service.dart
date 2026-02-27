import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MediaService {
  final String _apiBase = dotenv.env['API_BASE_URL'] ?? 'http://localhost:4000';

  /// Upload an image file to the server's Cloudinary proxy endpoint
  /// Returns a map containing { url, public_id, width, height, format }
  Future<Map<String, dynamic>> uploadImage(File imageFile) async {
    try {
      final uri = Uri.parse('$_apiBase/media/upload');
      final request = http.MultipartRequest('POST', uri);

      // Attach file as multipart field "file"
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'url': data['url'] ?? '',
          'public_id': data['public_id'] ?? '',
          'width': data['width'] ?? 0,
          'height': data['height'] ?? 0,
          'format': data['format'] ?? '',
        };
      } else {
        final error = json.decode(response.body);
        throw Exception(
          'Upload failed: ${error['error'] ?? 'unknown'} - ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Media upload error: $e');
    }
  }

  /// Delete an image by public_id (optional helper for future use)
  /// Requires server endpoint to support deletion
  Future<void> deleteImage(String publicId) async {
    // Placeholder for delete functionality if you implement /media/delete on server
    throw UnimplementedError('Delete endpoint not yet implemented on server');
  }
}
