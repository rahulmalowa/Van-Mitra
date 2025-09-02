// Report detail: image + map + sender info + Approve/Reject buttons

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/firestore_service.dart';

class ReportDetailScreen extends StatefulWidget {
  final String reportId;
  const ReportDetailScreen({super.key, required this.reportId});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  @override
  void initState() {
    super.initState();
    // mark report as seen once screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FirestoreService>().markSeen(widget.reportId);
    });
  }

  Future<Map<String, dynamic>> _getUser(String uid) async {
    if (uid.isEmpty) return {};
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return doc.data() ?? {};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report Detail')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reports')
            .doc(widget.reportId)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final d = snap.data!.data() as Map<String, dynamic>? ?? {};
          final senderId = d['senderId'] ?? '';
          final status = d['status'] ?? 'pending';

          final double lat = (d['location']?['lat'] ?? 0).toDouble();
          final double lng = (d['location']?['lng'] ?? 0).toDouble();
          final LatLng pos = LatLng(lat, lng);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if ((d['imageUrl'] ?? '').toString().isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    d['imageUrl'],
                    fit: BoxFit.cover,
                    loadingBuilder: (c, child, progress) {
                      if (progress == null) return child;
                      return const SizedBox(
                        height: 200,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 12),

              SizedBox(
                height: 220,
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(target: pos, zoom: 15),
                  markers: {Marker(markerId: const MarkerId('loc'), position: pos)},
                  zoomControlsEnabled: false,
                  myLocationButtonEnabled: false,
                  liteModeEnabled: true, // ✅ lighter, avoids frame skips
                ),
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  const Text(
                    'Status: ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Chip(label: Text(status)),
                  const Spacer(),
                  IconButton(
                    onPressed: () async {
                      final uri = Uri.parse(
                          'https://www.google.com/maps/search/?api=1&query=$lat,$lng');
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    },
                    icon: const Icon(Icons.map),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              FutureBuilder<Map<String, dynamic>>(
                future: _getUser(senderId),
                builder: (context, userSnap) {
                  final ud = userSnap.data ?? {};
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: (ud['profilePic'] ?? '').toString().isNotEmpty
                          ? NetworkImage(ud['profilePic'])
                          : null,
                      child: (ud['profilePic'] ?? '').toString().isEmpty
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    title: Text(ud['name'] ?? ''),
                    subtitle: Text(
                      '${ud['phone'] ?? ''}\n${ud['address'] ?? ''}',
                    ),
                    isThreeLine: true,
                  );
                },
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                      onPressed: () => context
                          .read<FirestoreService>()
                          .setStatus(widget.reportId, 'approved'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                      onPressed: () => context
                          .read<FirestoreService>()
                          .setStatus(widget.reportId, 'rejected'),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
