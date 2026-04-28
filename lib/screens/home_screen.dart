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

          // 🇪🇹 Gradient overlay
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

          // 🧠 CENTER CONTENT + BUTTON
          SafeArea(
            bottom: false, // Allows button to touch the absolute bottom
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.end, // Pushes everything to the bottom
              children: [
                // Text content now appears on top of the start button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    children: const [
                      Text(
                        'ETHI IMPOSTER',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 3,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Find the Imposter Among You',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40), // Space between text and button

                // 🔽 START BUTTON (Flush with bottom, space on sides)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SetupScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      height:
                          85, // Slightly taller since it's at the very bottom
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.20),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(35),
                          bottom: Radius.circular(
                              0), // Closed under (no bottom radius)
                        ),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.25),
                          width: 1.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black38,
                            blurRadius: 15,
                            offset: Offset(0, -3),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'START GAME',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 30,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
