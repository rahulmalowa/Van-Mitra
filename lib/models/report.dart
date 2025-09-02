// Report model: illegal logging/fire incident ki report
// imageUrl + location + status + seen flags manage karta hai

import 'package:cloud_firestore/cloud_firestore.dart';

class Report {
  final String id;                // Firestore doc id
  final String senderId;          // kisne bheja
  final String imageUrl;          // Firebase Storage URL
  final double lat;               // latitude
  final double lng;               // longitude
  final String status;            // "pending" | "approved" | "rejected"
  final bool seenByOfficer;       // officer ne dekha ya nahi (unread badge ke liye)
  final Timestamp timestamp;      // kab bheja

  Report({
    required this.id,
    required this.senderId,
    required this.imageUrl,
    required this.lat,
    required this.lng,
    required this.status,
    required this.seenByOfficer,
    required this.timestamp,
  });

  factory Report.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    return Report(
      id: doc.id,
      senderId: d['senderId'] ?? '',
      imageUrl: d['imageUrl'] ?? '',
      lat: (d['location']?['lat'] ?? 0).toDouble(),
      lng: (d['location']?['lng'] ?? 0).toDouble(),
      status: d['status'] ?? 'pending',
      seenByOfficer: d['seenByOfficer'] ?? false,
      timestamp: d['timestamp'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'senderId': senderId,
    'imageUrl': imageUrl,
    'location': {'lat': lat, 'lng': lng},
    'status': status,
    'seenByOfficer': seenByOfficer,
    'timestamp': timestamp,
  };
}
