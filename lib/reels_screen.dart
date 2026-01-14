import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReelsScreen extends StatelessWidget {
  const ReelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      // Extends the body behind the system navigation bar for full-screen immersion
      extendBodyBehindAppBar: true,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reels')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }
          
          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var reel = snapshot.data!.docs[index].data() as Map<String, dynamic>;
              
              return Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Video Placeholder (In production, replace with VideoPlayer)
                  Container(
                    color: Colors.black,
                    child: Center(
                      child: Icon(
                        Icons.play_circle_fill_rounded, 
                        color: Colors.white.withValues(alpha: 0.2), 
                        size: 80
                      )
                    ),
                  ),

                  // 2. Bottom Gradient Overlay (Crucial for text readability)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.2),
                            Colors.black.withValues(alpha: 0.8),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3. Leader Info & Caption
                  Positioned(
                    bottom: 30,
                    left: 16,
                    right: 80, // Leave room for right actions
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                              child: Text(
                                reel['leaderName']?[0] ?? "L",
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "@${reel['leaderName']}",
                              style: const TextStyle(
                                color: Colors.white, 
                                fontWeight: FontWeight.bold,
                                fontSize: 16
                              ),
                            ),
                            const SizedBox(width: 10),
                            // "Follow" tag for better engagement
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.white, width: 1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text("Follow", style: TextStyle(color: Colors.white, fontSize: 10)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          reel['caption'] ?? "",
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white, 
                            fontSize: 14,
                            height: 1.4
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 4. Right Side Action Bar
                  Positioned(
                    right: 12,
                    bottom: 40,
                    child: Column(
                      children: [
                        _buildAction(Icons.favorite_rounded, reel['likes']?.toString() ?? "0", Colors.redAccent),
                        _buildAction(Icons.comment_rounded, "12", Colors.white),
                        _buildAction(Icons.share_rounded, "Share", Colors.white),
                        const SizedBox(height: 20),
                        // Spinning Disk Animation Placeholder
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: SweepGradient(colors: [Colors.grey.shade800, Colors.black]),
                          ),
                          child: const Icon(Icons.music_note_rounded, color: Colors.white, size: 20),
                        ),
                      ],
                    ),
                  )
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildAction(IconData icon, String label, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 32, shadows: const [
            Shadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 2))
          ]),
          const SizedBox(height: 4),
          Text(
            label, 
            style: const TextStyle(
              color: Colors.white, 
              fontSize: 12, 
              fontWeight: FontWeight.w600,
              shadows: [Shadow(color: Colors.black54, blurRadius: 4)]
            )
          ),
        ],
      ),
    );
  }
}