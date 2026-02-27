import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get serverBaseUrl =>
      dotenv.env['SERVER_BASE_URL'] ?? 'http://10.0.2.2:4000';
  static String get locationIqKey => dotenv.env['LOCATIONIQ_API_KEY'] ?? '';
  static String get cloudinaryCloud => dotenv.env['CLOUDINARY_CLOUD'] ?? '';
  static String get cloudinaryPreset =>
      dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? '';
}
