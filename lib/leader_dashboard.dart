import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; 
import 'create_post_screen.dart';
import 'create_reel_screen.dart';
import 'chat_list_screen.dart';
import 'chat_screen.dart';

class LeaderDashboard extends StatelessWidget {
  const LeaderDashboard({super.key});

  // Formats timestamps for the chat list (e.g., "5:30 PM" or "Jan 12")
  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return "";
    DateTime date = timestamp.toDate();
    DateTime now = DateTime.now();
    if (date.day == now.day && date.month == now.month && date.year == now.year) {
      return DateFormat.jm().format(date);
    }
    return DateFormat.MMMd().format(date);
  }

  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? "";
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Leader Portal",
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      ),
                      Text(
                        "Managing your spiritual impact",
                        style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 15),
                      ),
                    ],
                  ),
                  _buildHeaderAction(Icons.settings_outlined),
                ],
              ),
              const SizedBox(height: 32),

              // 2. Quick Actions
              Row(
                children: [
                  _buildQuickAction(context, "New Post", Icons.add_box_rounded, primaryColor, const CreatePostScreen()),
                  const SizedBox(width: 16),
                  _buildQuickAction(context, "New Reel", Icons.video_library_rounded, const Color(0xFF8B5CF6), const CreateReelScreen()),
                ],
              ),
              const SizedBox(height: 32),

              // 3. Analytics Section
              const Text(
                "Engagement Overview", 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))
              ),
              const SizedBox(height: 16),
              
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.1, 
                children: [
                  _buildStatCard("Articles", Icons.description_rounded, primaryColor, 
                    FirebaseFirestore.instance.collection('posts').where('leaderUid', isEqualTo: uid).snapshots()),
                  _buildStatCard("Followers", Icons.people_alt_rounded, Colors.orange, 
                    FirebaseFirestore.instance.collection('users').doc(uid).collection('followers').snapshots()),
                  _buildStatCard("Reels", Icons.play_circle_fill_rounded, Colors.purpleAccent, 
                    FirebaseFirestore.instance.collection('reels').where('leaderUid', isEqualTo: uid).snapshots()),
                  _buildStatCard("Total Chats", Icons.chat_rounded, Colors.teal, 
                    FirebaseFirestore.instance.collection('chats').where('users', arrayContains: uid).snapshots()),
                ],
              ),
              const SizedBox(height: 32),

              // 4. Conversation List
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Recent Conversations", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ChatListScreen())),
                    child: const Text("View All"),
                  )
                ],
              ),
              const SizedBox(height: 12),
              _buildConversationInbox(uid, primaryColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderAction(IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(12), 
        border: Border.all(color: const Color(0xFFF1F5F9))
      ),
      child: IconButton(
        icon: Icon(icon, color: const Color(0xFF1E293B)),
        onPressed: () {},
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, String label, IconData icon, Color color, Widget destination) {
    return Expanded(
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => destination)),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.25), // Fixed Deprecated method
                blurRadius: 15, 
                offset: const Offset(0, 8)
              )
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(height: 10),
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, IconData icon, Color color, Stream<QuerySnapshot> stream) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        int count = snapshot.hasData ? snapshot.data!.docs.length : 0;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1), // Fixed Deprecated method
                  borderRadius: BorderRadius.circular(10)
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Text(
                count.toString(), 
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))
              ),
              Text(
                title, 
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 13, fontWeight: FontWeight.w500)
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConversationInbox(String uid, Color primaryColor) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('chats')
            .where('users', arrayContains: uid)
            .orderBy('timestamp', descending: true)
            .limit(5)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.red, fontSize: 12)),
            ));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.chat_bubble_outline_rounded, color: Colors.grey, size: 40),
                    SizedBox(height: 12),
                    Text("No active conversations yet", style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            );
          }
          
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: snapshot.data!.docs.length,
            separatorBuilder: (context, index) => const Divider(height: 1, indent: 70),
            itemBuilder: (context, index) {
              var chatData = snapshot.data!.docs[index].data() as Map<String, dynamic>;
              List users = chatData['users'] ?? [];
              String otherUserId = users.firstWhere((id) => id != uid, orElse: () => "");

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('users').doc(otherUserId).get(),
                builder: (context, userSnap) {
                  String name = "Worshiper";
                  if (userSnap.hasData && userSnap.data!.exists) {
                    name = userSnap.data!.get('name') ?? "Worshiper";
                  }
                  
                  bool hasUnread = false;
                  Timestamp? lastMsgTs = chatData['timestamp'];
                  Timestamp? lastSeenTs = chatData['lastSeen_$uid'];

                  if (lastMsgTs != null && (lastSeenTs == null || lastMsgTs.toDate().isAfter(lastSeenTs.toDate()))) {
                    hasUnread = true;
                  }

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: primaryColor.withValues(alpha: 0.1), // Fixed Deprecated method
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : "?", 
                        style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)
                      ),
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text(
                          _formatTimestamp(lastMsgTs),
                          style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade300),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      chatData['lastMessage'] ?? "No message", 
                      maxLines: 1, 
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: hasUnread ? Colors.black87 : Colors.blueGrey, 
                        fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal
                      ),
                    ),
                    trailing: hasUnread 
                      ? CircleAvatar(radius: 6, backgroundColor: primaryColor) 
                      : const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (context) => ChatScreen(otherUserId: otherUserId, otherUserName: name)
                    )),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}