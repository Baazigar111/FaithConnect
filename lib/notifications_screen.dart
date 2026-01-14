import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    // Removed the unused variable to fix the warning

    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text("Please log in")));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Activity Feed", 
          style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .collection('following')
            .snapshots(),
        builder: (context, followingSnapshot) {
          if (followingSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          List<String> followedIds = followingSnapshot.data?.docs.map((doc) => doc.id).toList() ?? [];

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('activities')
                .orderBy('timestamp', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

              final filteredDocs = snapshot.data!.docs.where((doc) {
                var data = doc.data() as Map<String, dynamic>;
                bool isPersonalAlert = data['targetUid'] == currentUser.uid;
                bool isFromFollowedLeader = data['targetUid'] == 'ALL' && followedIds.contains(data['fromUid']);
                bool isNotMe = data['fromUid'] != currentUser.uid;

                return (isPersonalAlert || isFromFollowedLeader) && isNotMe;
              }).toList();

              if (filteredDocs.isEmpty) {
                return _buildEmptyState(context); // Pass context to use theme colors
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount: filteredDocs.length,
                itemBuilder: (context, index) {
                  var activity = filteredDocs[index].data() as Map<String, dynamic>;
                  DateTime date = activity['timestamp'] != null 
                      ? (activity['timestamp'] as Timestamp).toDate() 
                      : DateTime.now();
                  
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _getIconColor(activity['type']).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _getIcon(activity['type']), 
                          color: _getIconColor(activity['type']), 
                          size: 22
                        ),
                      ),
                      title: Text(
                        activity['title'] ?? "Notification",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold, 
                          color: Color(0xFF1E293B),
                          fontSize: 15
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          activity['subtitle'] ?? "",
                          style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 13),
                        ),
                      ),
                      trailing: Text(
                        _formatTimestamp(date),
                        style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade300, fontWeight: FontWeight.w500),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  // --- Utility Functions ---

  String _formatTimestamp(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    return DateFormat('MMM d').format(date);
  }

  Widget _buildEmptyState(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.notifications_none_rounded, size: 60, color: primaryColor.withValues(alpha: 0.3)),
          ),
          const SizedBox(height: 24),
          const Text(
            "All caught up!",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 8),
          Text(
            "New updates from leaders you follow\nwill appear here.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 14),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(String? type) {
    switch (type) {
      case 'follow': return Icons.person_add_rounded;
      case 'post': return Icons.article_rounded;
      case 'reel': return Icons.play_circle_rounded;
      case 'message': return Icons.chat_bubble_rounded;
      default: return Icons.notifications_rounded;
    }
  }

  Color _getIconColor(String? type) {
    switch (type) {
      case 'follow': return const Color(0xFFF59E0B);
      case 'post': return const Color(0xFF3B82F6);
      case 'reel': return const Color(0xFF8B5CF6);
      case 'message': return const Color(0xFF10B981);
      default: return Colors.blueGrey;
    }
  }
}