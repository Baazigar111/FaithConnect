import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LeaderHome extends StatefulWidget {
  const LeaderHome({super.key});

  @override
  State<LeaderHome> createState() => _LeaderHomeState();
}

class _LeaderHomeState extends State<LeaderHome> {
  final _postController = TextEditingController();

  // Logic to save post to Firestore
  Future<void> _publishPost() async {
    if (_postController.text.isNotEmpty) {
      await FirebaseFirestore.instance.collection('posts').add({
        'content': _postController.text,
        'authorId': FirebaseAuth.instance.currentUser!.uid,
        'timestamp': FieldValue.serverTimestamp(),
        'authorName': FirebaseAuth.instance.currentUser!.displayName ?? "Leader",
      });
      _postController.clear();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Post Published!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Leader Dashboard"),
        actions: [IconButton(onPressed: () => FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout))],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _postController,
              decoration: const InputDecoration(hintText: "Share a spiritual message..."),
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _publishPost, child: const Text("Post to Feed")),
          ],
        ),
      ),
    );
  }
}