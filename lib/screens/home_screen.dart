// Home: camera se photo lo, current location lo, Map pe preview dikhao,
// "Send Report" dabao → Firestore reports me create ho, status "pending" dikhe.

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../services/firestore_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  File? pickedImage;
  LatLng? currentLatLng;
  bool sending = false;
  GoogleMapController? mapController;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    try {
      final pos = await LocationService().getCurrentPosition();
      if (mounted) {
        setState(() => currentLatLng = LatLng(pos.latitude, pos.longitude));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _pickImage() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );
    if (x != null && mounted) {
      setState(() => pickedImage = File(x.path));
    }
  }

  Future<void> _sendReport(
    StorageService storage,
    FirestoreService fs,
    String uid,
  ) async {
    if (pickedImage == null || currentLatLng == null) return;
    setState(() => sending = true);
    try {
      final url =
          await storage.uploadReportImage(file: pickedImage!, uid: uid);
      await fs.createReport(
        senderId: uid,
        imageUrl: url,
        lat: currentLatLng!.latitude,
        lng: currentLatLng!.longitude,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report sent')),
        );
        setState(() => pickedImage = null);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final fs = context.read<FirestoreService>();
    final storage = StorageService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Screen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _getLocation,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickImage,
        child: const Icon(Icons.camera_alt),
      ),
      body: Column(
        children: [
          // --- Map Preview ---
          SizedBox(
            height: 220,
            child: currentLatLng == null
                ? const Center(child: Text('Getting location...'))
                : GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: currentLatLng!,
                      zoom: 15,
                    ),
                    myLocationEnabled: true,
                    onMapCreated: (c) => mapController = c,
                    markers: {
                      Marker(
                        markerId: const MarkerId('me'),
                        position: currentLatLng!,
                        infoWindow: const InfoWindow(title: 'Your Location'),
                      ),
                    },
                  ),
          ),
          const SizedBox(height: 8),
          // --- Image Preview ---
          if (pickedImage != null)
            SizedBox(height: 150, child: Image.file(pickedImage!)),
          // --- Buttons ---
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.send),
                    label: const Text('Send Report'),
                    onPressed: (pickedImage != null &&
                            currentLatLng != null &&
                            !sending)
                        ? () => _sendReport(storage, fs, uid)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: currentLatLng == null
                      ? null
                      : () async {
                          final uri = Uri.parse(
                            'https://www.google.com/maps/search/?api=1&query=${currentLatLng!.latitude},${currentLatLng!.longitude}',
                          );
                          await launchUrl(uri,
                              mode: LaunchMode.externalApplication);
                        },
                  icon: const Icon(Icons.map),
                ),
              ],
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              'My Reports',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          // --- User Reports List ---
          Expanded(
            child: _UserReportsList(uid: uid, fs: fs),
          ),
        ],
      ),
    );
  }
}

/// User Reports List Widget with snapshot caching
class _UserReportsList extends StatefulWidget {
  final String uid;
  final FirestoreService fs;
  const _UserReportsList({required this.uid, required this.fs});

  @override
  State<_UserReportsList> createState() => _UserReportsListState();
}

class _UserReportsListState extends State<_UserReportsList> {
  List<QueryDocumentSnapshot>? _lastGoodDocs;
  late final Stream<QuerySnapshot> _stream;

  @override
  void initState() {
    super.initState();
    // ✅ create stream once
    _stream = widget.fs.userReportsStream(widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          if (_lastGoodDocs != null && _lastGoodDocs!.isNotEmpty) {
            return _buildList(_lastGoodDocs!); // fallback
          }
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return Center(child: Text('Error: ${snap.error}'));
        }

        final docs = snap.data?.docs ?? [];
        if (docs.isNotEmpty) {
          _lastGoodDocs = docs; // cache last good snapshot
        }

        if (_lastGoodDocs == null || _lastGoodDocs!.isEmpty) {
          return const Center(child: Text('No reports yet'));
        }

        return _buildList(_lastGoodDocs!);
      },
    );
  }

  Widget _buildList(List<QueryDocumentSnapshot> docs) {
    return ListView.builder(
      itemCount: docs.length,
      itemBuilder: (context, i) {
        final r = docs[i].data() as Map<String, dynamic>;
        final ts = (r['timestamp'] as Timestamp?)?.toDate();
        final when = ts == null ? '' : _dateFormatter.format(ts);
        final status = (r['status'] ?? 'pending') as String;

        return ListTile(
          leading: CircleAvatar(
            backgroundImage: CachedNetworkImageProvider(r['imageUrl']),
          ),
          title: Text('Status: ${status.toUpperCase()}'),
          subtitle: Text(when),
          trailing: Chip(
            label: Text(status),
            backgroundColor: status == 'approved'
                ? Colors.green.shade100
                : status == 'rejected'
                    ? Colors.red.shade100
                    : Colors.orange.shade100,
          ),
        );
      },
    );
  }
}

// ✅ Reuse one DateFormat instead of recreating for each item
final _dateFormatter = DateFormat('dd MMM, hh:mm a');
