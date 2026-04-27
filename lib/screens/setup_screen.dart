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
        backgroundColor: Colors.black.withOpacity(0.25),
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
          /// BACKGROUND IMAGE (LOW INTENSITY)
          Positioned.fill(
            child: Image.asset(
              'assets/images/ethiopia_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),

          /// LIGHT OVERLAY (LESS DARK → MORE VISIBLE)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.25),
            ),
          ),

          /// CONTENT
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 130),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// HEADER
                  const Text(
                    'Add Players',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 6),

                  /// PLAYER COUNT
                  Text(
                    'Players: ${players.length}   (3–20)',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 16),

                  /// PLAYER LIST
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: players.length,
                    itemBuilder: (ctx, idx) {
                      final p = players[idx];

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Container(
                          height: 70,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.25),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              /// NUMBER BOX (BLUE)
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${idx + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12),

                              /// TEXT FIELD
                              Expanded(
                                child: TextField(
                                  key: ValueKey(p.id),
                                  onChanged: (val) => p.name = val,
                                  controller:
                                      TextEditingController(text: p.name),
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),

                              /// DELETE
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

                  /// ADD BUTTON
                  Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: _addPlayer,
                      icon: const Icon(Icons.add),
                      label: const Text(
                        'Add Player',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// START BUTTON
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
                    color: Colors.blue,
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
                      color: Colors.white,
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