import 'package:flutter/material.dart';
import 'dart:ui'; // Required for PointMode and Grid Painting
import 'package:url_launcher/url_launcher.dart';
import '../models/player.dart';
import 'category_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  _SetupScreenState createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  List<Player> players = [];

  @override
  void initState() {
    super.initState();
    players = [
      Player(id: 'p1', name: 'Player 1'),
      Player(id: 'p2', name: 'Player 2'),
      Player(id: 'p3', name: 'Player 3'),
    ];
  }

  void _addPlayer() {
    if (players.length >= 20) return;
    final int nextIndex = players.length + 1;
    setState(() {
      players.add(Player(id: 'p$nextIndex', name: 'Player $nextIndex'));
    });
  }

  void _removePlayer(int index) {
    if (players.length <= 3) return;
    setState(() {
      players.removeAt(index);
    });
  }

  void _nextStep() {
    if (players.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Min 3 players required')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CategoryScreen(players: players)),
    );
  }

  Future<void> _sendEmail(String email) async {
    final Uri uri = Uri.parse('mailto:$email');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    // Unearthly Bright Brown Color
    const Color primaryBackground = Color(0xFF0F172A);

    return Scaffold(
      body: Stack(
        children: [
          // 1. Unearthly Background Base
          Positioned.fill(
            child: Container(color: primaryBackground),
          ),

          Column(
            children: [
              // Header with Floating Back Button
              SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _floatingCircleBtn(
                        icon: Icons.arrow_back_ios_new,
                        onTap: () => Navigator.pop(context),
                      ),
                      const Text(
                        'PLAYER SETUP',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          color: Color.fromARGB(255, 255, 255, 255),
                        ),
                      ),
                      _floatingCircleBtn(
                        icon: Icons.email_rounded,
                        onTap: () => _sendEmail('sintayehu2221@gmail.com'),
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
                  child: Column(
                    children: [
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: players.length,
                        itemBuilder: (ctx, idx) {
                          final p = players[idx];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              // CHANGE 2: Made text field background transparent
                              color: const Color.fromARGB(255, 252, 249, 249)
                                  .withOpacity(1),
                              borderRadius: BorderRadius.circular(25),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.4),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                )
                              ],
                            ),
                            child: Row(
                              children: [
                                const SizedBox(width: 15),
                                Expanded(
                                  child: TextField(
                                    key: ValueKey(p.id),
                                    onChanged: (val) => p.name = val,
                                    controller:
                                        TextEditingController(text: p.name),
                                    style: const TextStyle(
                                        color: Color.fromARGB(255, 0, 0, 0),
                                        fontWeight: FontWeight.bold),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      hintText: "Enter Name",
                                      hintStyle:
                                          TextStyle(color: Colors.white38),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _removePlayer(idx),
                                  icon: const Icon(Icons.remove_circle,
                                      color: Colors.redAccent, size: 28),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 15),

                      // Floating Add Button
                      GestureDetector(
                        onTap: _addPlayer,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 25, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 8)
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_circle, color: Colors.black),
                              SizedBox(width: 8),
                              Text("ADD PLAYER",
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // 3. Bottom CONTINUE Button
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 30, 0),
              child: GestureDetector(
                onTap: _nextStep,
                child: Container(
                  width: double.infinity,
                  height: 75,
                  decoration: const BoxDecoration(
                    // CHANGE 3: Changed bottom button to White
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(35)),
                    boxShadow: [
                      BoxShadow(color: Colors.black38, blurRadius: 15)
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'CONTINUE',
                    style: TextStyle(
                      // CHANGE 3b: Text on white button must be dark
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _floatingCircleBtn(
      {required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Icon(icon, color: Colors.black, size: 20),
      ),
    );
  }
}
