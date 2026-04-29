import 'package:flutter/material.dart';
import '../models/player.dart';
import './voting_screen.dart';
import 'dart:async';
import 'dart:math' as math;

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
  late List<Player> randomizedPlayers;
  // NEW FEATURE: Added variable to store the randomly chosen first speaker
  String? firstSpeaker;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.timerMinutes * 60;
    randomizedPlayers = List.from(widget.players)..shuffle();
  }

  void _startCountdown() {
    setState(() {
      _gameStarted = true;
      // FIX/REFINED: Randomly pick one name from the original player list
      final random = math.Random();
      firstSpeaker = widget.players[random.nextInt(widget.players.length)].name;
    });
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

  // 1. FIX: RESET showWord FIRST to hide the identity before changing player
  void _nextPlayer() async {
    setState(() => showWord = false); // Flip card back to front

    // Wait for the flip animation to finish (600ms) before changing the index
    await Future.delayed(const Duration(milliseconds: 600));

    if (currentIndex < randomizedPlayers.length - 1) {
      setState(() {
        currentIndex++;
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
        backgroundColor: const Color(0xFF1B2420), // Earthy Navy-Green
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // NEW FEATURE: Showing who starts the game
              Text(
                "FIRST SPEAKER",
                style: TextStyle(
                  color: const Color(0xFFD4A373).withOpacity(0.6),
                  fontSize: 14,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                firstSpeaker?.toUpperCase() ?? "",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 40),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 60.0),
                child: Divider(color: Colors.white10, thickness: 1),
              ),
              const SizedBox(height: 40),
              const Text(
                "TIME REMAINING",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _formatTime(_secondsRemaining),
                style: const TextStyle(
                  color: Color(0xFFD4A373),
                  fontSize: 80,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 50),
              ElevatedButton(
                onPressed: _goToVoting,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4A373),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  "VOTE NOW",
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1B2420),
                    letterSpacing: 1.5,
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
      backgroundColor: const Color(0xFF1B2420),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "PASS THE PHONE TO",
              style: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 14,
                letterSpacing: 1,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              currentPlayer.name.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 40),

            // 2. GLOWING 3D CARD
            GestureDetector(
              onTap: () => setState(() => showWord = true),
              child: TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: showWord ? 180 : 0),
                duration: const Duration(milliseconds: 600),
                builder: (context, double val, child) {
                  bool isBack = val >= 90;

                  // Dynamic Glow Color
                  Color glowColor = isBack
                      ? (currentPlayer.isImposter
                          ? Colors.redAccent
                          : const Color(0xFFCCD5AE))
                      : Colors.black45;

                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(val * math.pi / 180),
                    child: Container(
                      width: 280,
                      height: 380,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        color: isBack ? Colors.white : const Color(0xFF283618),
                        boxShadow: [
                          BoxShadow(
                            color: glowColor.withOpacity(0.5),
                            blurRadius: 30,
                            spreadRadius: 2,
                            offset: const Offset(0, 10),
                          ),
                        ],
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..rotateY(isBack ? math.pi : 0),
                          // 3. SECURITY: Empty widget while transitioning back to hide words
                          child: (isBack && showWord)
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
                  backgroundColor: const Color(0xFFCCD5AE), // Sage Green
                  minimumSize: const Size(220, 65),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 10,
                  shadowColor: Colors.black38,
                ),
                child: Text(
                  currentIndex < randomizedPlayers.length - 1
                      ? "NEXT PLAYER"
                      : "START THE ROUND",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1B2420),
                    letterSpacing: 1,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardFront() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.fingerprint,
            color: Color(0xFFCCD5AE),
            size: 60,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          "TAP TO REVEAL\nIDENTITY",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white38,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildCardBack(Player p) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          p.isImposter ? "ROLE ASSIGNED" : "SECRET WORD",
          style: const TextStyle(
            color: Colors.black38,
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 15),
        Text(
          p.isImposter
              ? "🕵️\nIMPOSTER"
              : (p.secretWord?.toUpperCase() ?? "ERROR"),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 38,
            color: p.isImposter ? Colors.red[800] : const Color(0xFF283618),
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 30),
        const Icon(
          Icons.visibility_off_rounded,
          color: Colors.black12,
          size: 30,
        ),
      ],
    );
  }
}
