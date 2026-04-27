import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/player.dart';
import '../widgets/custom_button.dart';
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

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Settings',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Contact Us',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              ListTile(
                leading: const Icon(Icons.email),
                title: const Text('ui designer'),
                subtitle: const Text('sintayehu2221@gmail.com'),
                onTap: () => _sendEmail('sintayehu2221@gmail.com'),
              ),

              ListTile(
                leading: const Icon(Icons.group),
                title: const Text('backend dev'),
                subtitle: const Text('hnatnael73@gmail.com'),
                onTap: () => _sendEmail('hnatnael73@gmail.com'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

      appBar: AppBar(
        backgroundColor: Colors.black.withOpacity(0.45),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Player Setup',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: _openSettings,
          )
        ],
      ),

      body: Stack(
        children: [
          // BACKGROUND IMAGE
          Positioned.fill(
            child: Image.asset(
              'assets/images/ethiopia_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // DARK OVERLAY (BETTER CONTRAST)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.45),
            ),
          ),

          // GRID
          Positioned.fill(
            child: CustomPaint(
              painter: _SubtleGridPainter(
                lineColor: Colors.white.withOpacity(0.06),
                gridSize: 26,
                strokeWidth: 1,
              ),
            ),
          ),

          // CONTENT
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 130),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add Players',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 8,
                          color: Colors.black,
                          offset: Offset(2, 2),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: players.length,
                    itemBuilder: (ctx, idx) {
                      final p = players[idx];

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Container(
                          height: 58,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.35),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.person, color: Colors.white),
                              const SizedBox(width: 10),

                              Expanded(
                                child: TextField(
                                  key: ValueKey(p.id),
                                  onChanged: (val) => p.name = val,
                                  controller:
                                      TextEditingController(text: p.name),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: 'Player ${idx + 1}',
                                    hintStyle: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),

                              IconButton(
                                onPressed: () => _removePlayer(idx),
                                icon: const Icon(Icons.delete,
                                    color: Colors.redAccent),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // ADD PLAYER BUTTON (MORE VISIBLE)
                  Center(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.20),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white30),
                      ),
                      child: TextButton.icon(
                        onPressed: _addPlayer,
                        icon: const Icon(Icons.add, color: Colors.white),
                        label: const Text(
                          'Add Player',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // START BUTTON (MORE VISIBLE + MEDIUM SIZE)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 25),
              child: GestureDetector(
                onTap: _nextStep,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 65, vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: const [
                      BoxShadow(color: Colors.black54, blurRadius: 14),
                    ],
                  ),
                  child: const Text(
                    'START',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.black,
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
}

class _SubtleGridPainter extends CustomPainter {
  final Color lineColor;
  final double gridSize;
  final double strokeWidth;

  _SubtleGridPainter({
    required this.lineColor,
    required this.gridSize,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}