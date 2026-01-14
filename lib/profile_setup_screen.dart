import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  String selectedFaith = 'Christianity';
  final TextEditingController _bioController = TextEditingController();
  bool isLoading = false;

  Future<void> _saveProfile() async {
    setState(() => isLoading = true);
    final user = FirebaseAuth.instance.currentUser;

    // Update the user document created during signup
    await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
      'faith': selectedFaith,
      'bio': _bioController.text.trim(),
      'setupComplete': true,
    });

    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Complete Your Profile", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            DropdownButtonFormField<String>(
              initialValue: selectedFaith,
              decoration: const InputDecoration(labelText: "Select your Faith"),
              items: ['Christianity', 'Islam', 'Judaism', 'Other'].map((f) => 
                DropdownMenuItem(value: f, child: Text(f))).toList(),
              onChanged: (val) => setState(() => selectedFaith = val!),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _bioController,
              decoration: const InputDecoration(labelText: "Short Bio (For Leaders)", border: OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 30),
            isLoading 
              ? const CircularProgressIndicator() 
              : ElevatedButton(onPressed: _saveProfile, child: const Text("Finish Setup")),
          ],
        ),
      ),
    );
  }
}