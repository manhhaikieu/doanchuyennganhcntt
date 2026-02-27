import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Reference ref(String path) => _storage.ref(path);

  Future<String> uploadFile(String path, File file) async {
    final r = ref(path);
    final task = await r.putFile(file);
    return task.ref.getDownloadURL();
  }
}
