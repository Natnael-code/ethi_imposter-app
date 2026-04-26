import 'package:flutter/material.dart';
import '../models/player.dart';
import './voting_screen.dart';
import 'dart:async';
import 'dart:math' as math; // Required for card rotation

class WordRevealScreen extends StatefulWidget {
  final List<Player> players;
  final int timerMinutes;
  final dynamic category;
  final int imposterCount;

  const WordRevealScreen({
    super.key,
    required this.players,
    required this.timerMinutes,
    required this.category,
    required this.imposterCount,
  });

  @override
  _WordRevealScreenState createState() => _WordRevealScreenState();
}

class _WordRevealScreenState extends State<WordRevealScreen> {
  int currentIndex = 0;
  bool showWord = false;
  int _secondsRemaining = 0;
  Timer? _timer;
  bool _gameStarted = false;

  // 1. Randomization Logic
  late List<Player> randomizedPlayers;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.timerMinutes * 60;
    // Shuffle the players list so the order is different every game
    randomizedPlayers = List.from(widget.players)..shuffle();
  }

  void _startCountdown() {
    setState(() => _gameStarted = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
        _goToVoting();
      }
    });
  }

  void _goToVoting() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => VotingScreen(
          players: widget.players,
          category: widget.category,
          imposterCount: widget.imposterCount,
          timerMinutes: widget.timerMinutes,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _nextPlayer() {
    if (currentIndex < randomizedPlayers.length - 1) {
      setState(() {
        currentIndex++;
        showWord = false;
      });
    } else {
      _startCountdown();
    }
  }

  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_gameStarted) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F0F1E),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "TIME REMAINING",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _formatTime(_secondsRemaining),
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 80,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 50),
              ElevatedButton(
                onPressed: _goToVoting,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "VOTE NOW",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final currentPlayer = randomizedPlayers[currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E), // Modern dark navy
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Pass to",
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 18,
              ),
            ),
            Text(
              currentPlayer.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 40),

            // 2. Modern 3D Animated Card
            GestureDetector(
              onTap: () => setState(() => showWord = true),
              child: TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: showWord ? 180 : 0),
                duration: const Duration(milliseconds: 600),
                builder: (context, double val, child) {
                  // Logic to flip the content halfway through the rotation
                  bool isBack = val >= 90;
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001) // Perspective
                      ..rotateY(val * math.pi / 180),
                    child: Container(
                      width: 300,
                      height: 400,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: isBack
                            ? LinearGradient(
                                colors: [Colors.white, Colors.grey[200]!],
                              )
                            : const LinearGradient(
                                colors: [Color(0xFF2E2E4E), Color(0xFF161625)],
                              ),
                        boxShadow: [
                          BoxShadow(
                            color: isBack
                                ? Colors.blue.withOpacity(0.3)
                                : Colors.black54,
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                        border: Border.all(color: Colors.white10, width: 1),
                      ),
                      child: Center(
                        child: Transform(
                          // Flip text back so it isn't mirrored
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..rotateY(isBack ? math.pi : 0),
                          child: isBack
                              ? _buildCardBack(currentPlayer)
                              : _buildCardFront(),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 50),
            if (showWord)
              ElevatedButton(
                onPressed: _nextPlayer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigoAccent,
                  minimumSize: const Size(200, 60),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Text(
                  currentIndex < randomizedPlayers.length - 1
                      ? "NEXT PLAYER"
                      : "START THE ROUND",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // UI Component for the Un-flipped card
  Widget _buildCardFront() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.touch_app, color: Colors.white54, size: 50),
        SizedBox(height: 15),
        Text(
          "TAP TO REVEAL\nYOUR IDENTITY",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white54,
            fontSize: 18,
            fontWeight: FontWeight.w300,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  // UI Component for the Revealed card
  Widget _buildCardBack(Player p) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          p.isImposter ? "YOU ARE THE" : "YOUR WORD IS",
          style: TextStyle(
            color: Colors.black54,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          p.isImposter
              ? "🕵️\nIMPOSTER"
              : (p.secretWord?.toUpperCase() ?? "NO WORD"), // Add ?. and ??
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 34,
            color: p.isImposter ? Colors.red[700] : Colors.blue[900],
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          "Don't let the others see!",
          style: TextStyle(
            color: Colors.black26,
            fontSize: 12,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}
