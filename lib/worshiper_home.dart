import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WorshiperHome extends StatelessWidget {
  const WorshiperHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Worshiper Home"),
        actions: [
          IconButton(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: const Center(child: Text("Welcome, Worshiper! This is your feed.")),
    );
  }
}