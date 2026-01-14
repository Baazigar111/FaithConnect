import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'create_post_screen.dart'; 
import 'leader_list_screen.dart';
import 'reels_screen.dart';
import 'leader_dashboard.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String? userRole;
  bool _isLoadingRole = true;

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (mounted) {
          setState(() {
            userRole = doc.data()?['role'] ?? 'Worshiper';
            _isLoadingRole = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingRole = false);
    }
  }

  Widget _buildNotificationIcon() {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, userSnapshot) {
        Timestamp? lastSeenTs = userSnapshot.data?.data() != null 
            ? (userSnapshot.data!.data() as Map<String, dynamic>)['lastSeenAlerts'] 
            : null;
        DateTime lastSeen = lastSeenTs?.toDate() ?? DateTime.now().subtract(const Duration(days: 30));

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .collection('following')
              .snapshots(),
          builder: (context, followingSnapshot) {
            List<String> followedIds = followingSnapshot.hasData 
                ? followingSnapshot.data!.docs.map((doc) => doc.id).toList() 
                : [];

            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('activities')
                  .orderBy('timestamp', descending: true)
                  .limit(1)
                  .snapshots(),
              builder: (context, snapshot) {
                bool showRedDot = false;

                if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                  var data = snapshot.data!.docs.first.data() as Map<String, dynamic>;
                  Timestamp? ts = data['timestamp'] as Timestamp?;

                  if (ts != null) {
                    DateTime notificationTime = ts.toDate();
                    bool isRelevant = (data['targetUid'] == uid) || 
                                     (data['targetUid'] == 'ALL' && followedIds.contains(data['fromUid']));

                    if (notificationTime.isAfter(lastSeen) && 
                        data['fromUid'] != uid && 
                        _selectedIndex != 3 &&
                        isRelevant) {
                      showRedDot = true;
                    }
                  }
                }

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(_selectedIndex == 3 ? Icons.notifications_rounded : Icons.notifications_none_rounded),
                    if (showRedDot)
                      Positioned(
                        right: -1, top: -1,
                        child: Container(
                          width: 11, height: 11,
                          decoration: BoxDecoration(
                            color: Colors.redAccent, 
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2)
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingRole) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final List<Widget> pages = [
      const ExploreFeedSection(),
      const ReelsScreen(),
      const LeaderListScreen(),
      const NotificationsScreen(),
      if (userRole == 'Religious Leader') const LeaderDashboard(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser?.uid).snapshots(),
          builder: (context, snapshot) {
            final userData = snapshot.data?.data() as Map<String, dynamic>?;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Welcome,", style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 13, fontWeight: FontWeight.w500)),
                Text(userData?['name'] ?? 'Faith User', 
                  style: const TextStyle(color: Color(0xFF1E293B), fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            );
          },
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
            child: IconButton(
              icon: const Icon(Icons.logout_rounded, color: Color(0xFF1E293B), size: 20), 
              onPressed: () => FirebaseAuth.instance.signOut()
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: const Offset(0, -5))]
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() => _selectedIndex = index);
            if (index == 3) {
              FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser?.uid).update({
                'lastSeenAlerts': FieldValue.serverTimestamp(),
              });
            }
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: Theme.of(context).colorScheme.primary,
          unselectedItemColor: Colors.blueGrey.shade300,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
          items: [
            const BottomNavigationBarItem(icon: Icon(Icons.auto_awesome_mosaic_rounded), label: 'Explore'),
            const BottomNavigationBarItem(icon: Icon(Icons.play_circle_outline_rounded), label: 'Reels'),
            const BottomNavigationBarItem(icon: Icon(Icons.church_rounded), label: 'Leaders'),
            BottomNavigationBarItem(icon: _buildNotificationIcon(), label: 'Alerts'),
            if (userRole == 'Religious Leader')
              const BottomNavigationBarItem(icon: Icon(Icons.space_dashboard_rounded), label: 'Admin'),
          ],
        ),
      ),
      floatingActionButton: (userRole == 'Religious Leader' && _selectedIndex == 0)
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreatePostScreen())),
              backgroundColor: Theme.of(context).colorScheme.primary,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text("Post", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }
}

class ExploreFeedSection extends StatelessWidget {
  const ExploreFeedSection({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor: Colors.blueGrey.shade300,
              indicatorColor: Theme.of(context).colorScheme.primary,
              indicatorSize: TabBarIndicatorSize.label,
              indicatorWeight: 3,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              tabs: const [Tab(text: "Discover"), Tab(text: "Following")],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildPostStream(isExplore: true),
                _buildPostStream(isExplore: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostStream({required bool isExplore}) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (isExplore) {
      return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('posts')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          return _buildListView(snapshot.data!.docs);
        },
      );
    } else {
      return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('following')
            .snapshots(),
        builder: (context, followingSnap) {
          if (!followingSnap.hasData) return const Center(child: CircularProgressIndicator());
          List<String> followedIds = followingSnap.data!.docs.map((doc) => doc.id).toList();

          if (followedIds.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline_rounded, size: 64, color: Colors.blueGrey.shade100),
                  const SizedBox(height: 16),
                  Text("Follow leaders to see their posts", style: TextStyle(color: Colors.blueGrey.shade400)),
                ],
              ),
            );
          }

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('posts')
                .where('leaderUid', whereIn: followedIds)
                .snapshots(),
            builder: (context, postSnap) {
              if (!postSnap.hasData) return const Center(child: CircularProgressIndicator());
              return _buildListView(postSnap.data!.docs);
            },
          );
        },
      );
    }
  }

  Widget _buildListView(List<DocumentSnapshot> docs) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        var data = docs[index].data() as Map<String, dynamic>;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
            border: Border.all(color: const Color(0xFFF1F5F9))
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  child: Text(data['leaderName']?[0] ?? "L", style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                ),
                title: Text(data['leaderName'] ?? "Leader", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                subtitle: const Text("Faith Leader", style: TextStyle(fontSize: 12)),
                trailing: IconButton(icon: const Icon(Icons.more_horiz, size: 20), onPressed: () {}),
              ),
              if (data['imageUrl'] != null) // Placeholder for if you add images later
                Container(
                  height: 200,
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.image, color: Colors.grey),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(data['caption'] ?? "", style: const TextStyle(fontSize: 14, height: 1.4, color: Color(0xFF334155))),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    TextButton.icon(onPressed: () {}, icon: const Icon(Icons.favorite_border_rounded, size: 20), label: const Text("Like")),
                    TextButton.icon(onPressed: () {}, icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20), label: const Text("Comment")),
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }
}