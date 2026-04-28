import 'package:flutter/material.dart';
import 'setup_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🌄 Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/ethiopia_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // 🔥 Dark overlay
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.6),
            ),
          ),

          // 🇪🇹 Ethiopian gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.withOpacity(0.3),
                    Colors.yellow.withOpacity(0.2),
                    Colors.red.withOpacity(0.3),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // 🧠 Content pushed to the bottom
          // 🧠 Content pushed to the bottom with Safe Space
          SafeArea(
            // 1. Added SafeArea to prevent it from touching the physical screen edge
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: // 🧠 Content
                  Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Title and Subtitle
                  const Text(
                    'ETHI IMPOSTER',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Find the Imposter Among You',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ▶ The Bottom-Pinned Button
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SetupScreen()),
                      );
                    },
                    child: Container(
                      width: double.infinity, // Full width
                      height: 85, // Tall enough to feel like a solid base
                      margin: const EdgeInsets.symmetric(
                          horizontal: 20), // Space on left/right ONLY
                      decoration: BoxDecoration(
                        color:
                            Colors.white.withOpacity(0.2), // Transparent White
                        // Rounded only at the top to make it look "attached" to the bottom
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Padding(
                        padding:
                            EdgeInsets.only(bottom: 10), // Adjust text position
                        child: Text(
                          'START GAME',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 30,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
