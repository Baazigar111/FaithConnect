import 'package:flutter/material.dart';
import 'signup_screen.dart';
import 'login_screen.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Access the primary color from our advanced theme
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Background Decorative Element (Subtle soft circle)
            Positioned(
              top: -100,
              right: -100,
              child: CircleAvatar(
                radius: 150,
                backgroundColor: primaryColor.withValues(alpha: 0.05),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 1. Advanced Branding Section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.church_rounded, 
                      size: 70, 
                      color: primaryColor
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    "FaithConnect",
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 36,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Connecting hearts through faith.\nA bridge between leaders and worshipers.",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                      fontSize: 16,
                      color: Colors.blueGrey.shade600, // Fixed: Using blueGrey instead of slate
                    ),
                  ),
                  const SizedBox(height: 80),

                  // 2. CTA Section (Modern Buttons)
                  _buildCTAButton(
                    context,
                    label: "I'm a Worshiper",
                    isPrimary: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SignUpScreen()),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCTAButton(
                    context,
                    label: "I'm a Religious Leader",
                    isPrimary: false,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SignUpScreen()),
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // 3. Modern Login Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Already have an account? ",
                        style: TextStyle(color: Colors.blueGrey.shade400),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                        ),
                        child: Text(
                          "Login",
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCTAButton(BuildContext context, {required String label, required bool isPrimary, required VoidCallback onTap}) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: double.infinity,
      height: 62, 
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? primaryColor : Colors.white,
          foregroundColor: isPrimary ? Colors.white : primaryColor,
          side: isPrimary ? BorderSide.none : BorderSide(color: Colors.grey.shade300),
          elevation: isPrimary ? 4 : 0,
          shadowColor: primaryColor.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 17, 
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}