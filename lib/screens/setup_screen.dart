import 'package:flutter/material.dart';
import 'dart:ui';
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
  // ADDED: ScrollController to handle auto-scrolling
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    players = [
      Player(id: 'p1', name: 'Player 1'),
      Player(id: 'p2', name: 'Player 2'),
      Player(id: 'p3', name: 'Player 3'),
    ];
  }

  // ADDED: Logic to scroll to bottom automatically
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _addPlayer() {
    if (players.length >= 20) return;
    final int nextIndex = players.length + 1;
    setState(() {
      players.add(Player(id: 'p$nextIndex', name: 'Player $nextIndex'));
    });
    _scrollToBottom(); // Trigger scroll after adding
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

  // CHANGED: Now shows a list of contacts instead of opening one email
  void _showContactOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "CONTACT CONTRIBUTORS",
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16),
              ),
              const SizedBox(height: 20),
              _contactTile("Sintayehu", "sintayehu2221@gmail.com"),
              _contactTile("Natnael", "hnatnael73@gmail.com"), // Add yours here
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _contactTile(String name, String email) {
    return ListTile(
      leading: const Icon(Icons.person, color: Colors.white),
      title: Text(name, style: const TextStyle(color: Colors.white)),
      subtitle: Text(email, style: const TextStyle(color: Colors.white70)),
      trailing: const Icon(Icons.send, color: Colors.blueAccent),
      onTap: () async {
        final Uri uri = Uri.parse('mailto:$email');
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBackground = Color(0xFF0F172A);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(color: primaryBackground),
          ),
          Column(
            children: [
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
                        onTap: _showContactOptions, // CHANGED to show list
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController, // ADDED: Controller linked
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
