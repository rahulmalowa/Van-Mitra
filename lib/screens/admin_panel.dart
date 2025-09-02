// Admin (Officer) Panel: WhatsApp style list of reports with unread badge.
// Tap → detail view, jahan approve/reject + mark seen hoga.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import 'report_detail_screen.dart';

class AdminPanel extends StatelessWidget {
  const AdminPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final fs = context.read<FirestoreService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Officer Panel')),
      body: StreamBuilder<QuerySnapshot>(
        stream: fs.allReportsStream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return const Center(child: Text('No incoming reports'));
          }

          final docs = snap.data!.docs;

          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(height: 0),
            itemBuilder: (context, i) {
              final data = docs[i].data()! as Map<String, dynamic>;

              final ts = (data['timestamp'] as Timestamp?)?.toDate();
              final when = ts == null ? '' : _dateFormatter.format(ts);

              final unread = !(data['seenByOfficer'] ?? false);
              final status = (data['status'] ?? 'pending') as String;

              return _ReportTile(
                id: docs[i].id,
                imageUrl: data['imageUrl'] ?? '',
                status: status,
                time: when,
                unread: unread,
              );
            },
          );
        },
      ),
    );
  }
}

// ✅ Cache DateFormat to avoid re-creating it every row
final _dateFormatter = DateFormat('dd MMM, hh:mm a');

class _ReportTile extends StatelessWidget {
  final String id;
  final String imageUrl;
  final String status;
  final String time;
  final bool unread;

  const _ReportTile({
    required this.id,
    required this.imageUrl,
    required this.status,
    required this.time,
    required this.unread,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Stack(
        children: [
          CircleAvatar(
            backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
            child: imageUrl.isEmpty ? const Icon(Icons.report) : null,
          ),
          if (unread)
            const Positioned(
              right: 0,
              bottom: 0,
              child: _UnreadDot(),
            ),
        ],
      ),
      title: Text('Status: ${status.toUpperCase()}'),
      subtitle: Text(time),
      trailing: unread
          ? const Text('UNREAD', style: TextStyle(color: Colors.green))
          : const SizedBox(),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReportDetailScreen(reportId: id),
          ),
        );
      },
    );
  }
}

class _UnreadDot extends StatelessWidget {
  const _UnreadDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: Colors.green,
        shape: BoxShape.circle,
      ),
    );
  }
}
