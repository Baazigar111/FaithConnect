import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'chat_screen.dart';

class LeaderProfileScreen extends StatelessWidget {
  final String leaderId;
  final String leaderName;
  final String faith;

  const LeaderProfileScreen({
    super.key,
    required this.leaderId,
    required this.leaderName,
    required this.faith,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(icon: const Icon(Icons.share_outlined, color: Colors.black), onPressed: () {}),
          ],
        ),
        body: Column(
          children: [
            // 1. Profile Header Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: primaryColor.withValues(alpha: 0.1),
                    child: Text(
                      leaderName[0].toUpperCase(),
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: primaryColor),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    leaderName,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      faith,
                      style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatColumn("Posts", "posts"),
                      _buildDivider(),
                      _buildStatColumn("Followers", "followers", isSubCollection: true),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // 3. Bio Section
                  FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection('users').doc(leaderId).get(),
                    builder: (context, snapshot) {
                      final data = snapshot.data?.data() as Map<String, dynamic>?;
                      String bio = data?['bio'] ?? "Spiritual Leader & Guide devoted to sharing faith and wisdom.";
                      
                      return Text(
                        bio,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.blueGrey.shade600, height: 1.5),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // 4. Primary Action Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            otherUserId: leaderId,
                            otherUserName: leaderName,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.chat_bubble_rounded, size: 20),
                      label: const Text("Start Conversation", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // 5. Content Tabs
            TabBar(
              labelColor: primaryColor,
              unselectedLabelColor: Colors.blueGrey.shade300,
              indicatorColor: primaryColor,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.label,
              tabs: const [
                Tab(child: Text("Articles", style: TextStyle(fontWeight: FontWeight.bold))),
                Tab(child: Text("Reels", style: TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
            
            Expanded(
              child: Container(
                color: const Color(0xFFF8FAFC),
                child: TabBarView(
                  children: [
                    _buildContentList(isReel: false),
                    _buildContentList(isReel: true),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Statistics Helper
  Widget _buildStatColumn(String label, String collection, {bool isSubCollection = false}) {
    Query query = isSubCollection 
      ? FirebaseFirestore.instance.collection('users').doc(leaderId).collection(collection)
      : FirebaseFirestore.instance.collection(collection).where('leaderUid', isEqualTo: leaderId);

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snap) {
        String count = snap.hasData ? snap.data!.docs.length.toString() : "0";
        return Column(
          children: [
            Text(count, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            Text(label, style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade400)),
          ],
        );
      },
    );
  }

  Widget _buildDivider() => Container(height: 24, width: 1, color: Colors.grey.shade200);

  // Content List Helper
  Widget _buildContentList({required bool isReel}) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection(isReel ? 'reels' : 'posts')
          .where('leaderUid', isEqualTo: leaderId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        if (snapshot.data!.docs.isEmpty) {
          return Center(child: Text("No content available", style: TextStyle(color: Colors.blueGrey.shade300)));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var data = snapshot.data!.docs[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF1F5F9)),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(isReel ? Icons.play_arrow_rounded : Icons.description_outlined, color: Colors.blueGrey),
                ),
                title: Text(
                  data['caption'] ?? "Untitled",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
              ),
            );
          },
        );
      },
    );
  }
}