import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';
import 'landing_screen.dart'; // Make sure this is your starting screen name

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // This listens to the sign-out events you see in your logs
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        // If snapshot has a user, they are logged in
        if (snapshot.hasData) {
          return const HomeScreen();
        }
        // Otherwise, show the landing screen to start again
        return const LandingScreen();
      },
    );
  }
}