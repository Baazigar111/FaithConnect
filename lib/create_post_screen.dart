import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _captionController = TextEditingController();
  bool _isLoading = false;

  Future<void> _uploadPost() async {
    final String text = _captionController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user!.uid).get();
      final String leaderName = userDoc.data()?['name'] ?? "Faith Leader";

      WriteBatch batch = FirebaseFirestore.instance.batch();

      DocumentReference postRef = FirebaseFirestore.instance.collection('posts').doc();
      batch.set(postRef, {
        'leaderUid': user.uid,
        'leaderName': leaderName,
        'caption': text,
        'createdAt': FieldValue.serverTimestamp(),
        'likes': 0,
        'comments': 0,
      });

      DocumentReference activityRef = FirebaseFirestore.instance.collection('activities').doc();
      batch.set(activityRef, {
        'type': 'post',
        'title': 'New Post from $leaderName',
        'subtitle': text.length > 50 ? "${text.substring(0, 50)}..." : text,
        'timestamp': FieldValue.serverTimestamp(),
        'targetUid': 'ALL', 
        'fromUid': user.uid,
        'leaderUid': user.uid,
      });

      await batch.commit();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint("Post Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "New Article", 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _isLoading 
              ? const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)))
              : ElevatedButton(
                  onPressed: _uploadPost,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  child: const Text("Post", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Leader Preview Bar
          FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser?.uid).get(),
            builder: (context, snapshot) {
              final name = snapshot.data?.get('name') ?? "Leader";
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: primaryColor.withValues(alpha: 0.1),
                      child: Text(name[0], style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const Text("Public Post", style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),

          // 2. Main Input Area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _captionController,
                maxLines: null, // Dynamic height
                style: const TextStyle(fontSize: 18, height: 1.5, color: Color(0xFF334155)),
                decoration: const InputDecoration(
                  hintText: "What is on your heart today?",
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 18),
                  border: InputBorder.none,
                ),
                autofocus: true,
              ),
            ),
          ),

          // 3. Formatting Toolbar (Visual Placeholder for Future Features)
          Container(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 10, left: 16, right: 16, top: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              children: [
                IconButton(icon: const Icon(Icons.image_outlined, color: Colors.blueGrey), onPressed: () {}),
                IconButton(icon: const Icon(Icons.link_rounded, color: Colors.blueGrey), onPressed: () {}),
                IconButton(icon: const Icon(Icons.format_list_bulleted_rounded, color: Colors.blueGrey), onPressed: () {}),
                const Spacer(),
                Text(
                  "${_captionController.text.length} characters",
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}