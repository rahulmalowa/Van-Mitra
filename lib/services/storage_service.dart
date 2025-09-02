import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final _storage = FirebaseStorage.instance;

  Future<String> uploadReportImage({
    required File file,
    required String uid,
  }) async {
    try {
      if (!await file.exists()) {
        throw Exception('File does not exist: ${file.path}');
      }

      // Path: reports/<uid>/<timestamp>.jpg
      final ts = DateTime.now().millisecondsSinceEpoch;
      final ref = _storage.ref().child('reports/$uid/$ts.jpg');

      final uploadTask = ref.putFile(file);

      // Wait until upload is complete
      final snapshot = await uploadTask.whenComplete(() {});

      // Check if upload failed
      if (snapshot.state != TaskState.success) {
        throw Exception('Upload failed');
      }

      // Now get the download URL
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload report image: $e');
    }
  }

  Future<String> uploadProfileImage({
    required File file,
    required String uid,
  }) async {
    try {
      if (!await file.exists()) {
        throw Exception('File does not exist: ${file.path}');
      }

      final ref = _storage.ref().child('profiles/$uid.jpg');
      final uploadTask = ref.putFile(file);

      final snapshot = await uploadTask.whenComplete(() {});

      if (snapshot.state != TaskState.success) {
        throw Exception('Upload failed');
      }

      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload profile image: $e');
    }
  }
}
