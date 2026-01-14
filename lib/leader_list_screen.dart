import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'leader_profile_screen.dart';

class LeaderListScreen extends StatelessWidget {
  const LeaderListScreen({super.key});

  // LOGIC PRESERVED: Follow/Unfollow & Activity Trigger
  Future<void> _toggleFollow(String leaderId, String leaderName, bool currentlyFollowing) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final userRef = FirebaseFirestore.instance.collection('users').doc(currentUser.uid);
    final leaderRef = FirebaseFirestore.instance.collection('users').doc(leaderId);

    try {
      WriteBatch batch = FirebaseFirestore.instance.batch();

      if (currentlyFollowing) {
        batch.delete(userRef.collection('following').doc(leaderId));
        batch.delete(leaderRef.collection('followers').doc(currentUser.uid));
      } else {
        final myDoc = await userRef.get();
        String myName = myDoc.data()?['name'] ?? "A Worshiper";

        batch.set(userRef.collection('following').doc(leaderId), {
          'leaderName': leaderName,
          'leaderId': leaderId,
          'followedAt': FieldValue.serverTimestamp(),
        });

        batch.set(leaderRef.collection('followers').doc(currentUser.uid), {
          'worshiperName': myName,
          'worshiperId': currentUser.uid,
          'followedAt': FieldValue.serverTimestamp(),
        });

        DocumentReference activityRef = FirebaseFirestore.instance.collection('activities').doc();
        batch.set(activityRef, {
          'type': 'follow',
          'title': 'New Follower!',
          'subtitle': '$myName started following you',
          'timestamp': FieldValue.serverTimestamp(),
          'targetUid': leaderId,
          'fromUid': currentUser.uid,
          'leaderUid': leaderId,
        });
      }
      await batch.commit();
    } catch (e) {
      debugPrint("Error toggling follow: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    if (currentUser == null) return const Center(child: Text("Please login"));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Modern slate background
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: 'Religious Leader')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var leader = snapshot.data!.docs[index];
              var leaderData = leader.data() as Map<String, dynamic>;
              String leaderId = leader.id;
              String leaderName = leaderData['name'] ?? "Faith Leader";

              if (leaderId == currentUser.uid) return const SizedBox.shrink();

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LeaderProfileScreen(
                        leaderId: leaderId,
                        leaderName: leaderName,
                        faith: leaderData['faith'] ?? "Faith",
                      ),
                    ),
                  ),
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: primaryColor.withValues(alpha: 0.1),
                    child: Text(
                      leaderName[0].toUpperCase(),
                      style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                  ),
                  title: Text(
                    leaderName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF1E293B)),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Row(
                      children: [
                        Icon(Icons.auto_awesome, size: 14, color: primaryColor),
                        const SizedBox(width: 4),
                        Text(
                          leaderData['faith'] ?? "Spiritual Leader",
                          style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  trailing: StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(currentUser.uid)
                        .collection('following')
                        .doc(leaderId)
                        .snapshots(),
                    builder: (context, followSnap) {
                      bool isFollowing = followSnap.hasData && followSnap.data!.exists;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        child: ElevatedButton(
                          onPressed: () => _toggleFollow(leaderId, leaderName, isFollowing),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isFollowing ? Colors.grey.shade100 : primaryColor,
                            foregroundColor: isFollowing ? Colors.grey.shade700 : Colors.white,
                            elevation: isFollowing ? 0 : 2,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(isFollowing ? "Following" : "Follow", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 80, color: Colors.blueGrey.shade100),
          const SizedBox(height: 16),
          const Text("No spiritual leaders found", style: TextStyle(color: Colors.blueGrey, fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}