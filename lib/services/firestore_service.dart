// FirestoreService: users + reports collections ke CRUD + streams
// Officer panel ke liye queries, seen/approve/reject updates yahin honge.

import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  // User doc update (profile changes)
  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      _db.collection('users').doc(uid).set(data, SetOptions(merge: true));

  // Current user ki reports stream (status live updates)
   Stream<QuerySnapshot> userReportsStream(String uid) {
    return _db
        .collection('reports')
        .where('senderId', isEqualTo: uid)
        .orderBy('timestamp', descending: true) // important
        .snapshots();
  }

  // Officer: saari reports stream (latest top)
  Stream<QuerySnapshot> allReportsStream() => _db
      .collection('reports')
      .orderBy('timestamp', descending: true)
      .snapshots();

  // Report create
  Future<void> createReport({
    required String senderId,
    required String imageUrl,
    required double lat,
    required double lng,
  }) async {
    await _db.collection('reports').add({
      'senderId': senderId,
      'imageUrl': imageUrl,
      'location': {'lat': lat, 'lng': lng},
      'status': 'pending',
      'seenByOfficer': false,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Officer: mark seen
  Future<void> markSeen(String reportId) =>
      _db.collection('reports').doc(reportId).set(
        {'seenByOfficer': true},
        SetOptions(merge: true),
      );

  // Officer: approve/reject
  Future<void> setStatus(String reportId, String status) =>
      _db.collection('reports').doc(reportId).set(
        {'status': status, 'seenByOfficer': true},
        SetOptions(merge: true),
      );
}
