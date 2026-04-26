import 'package:flutter/material.dart';
import '../models/player.dart';
import '../game_logic.dart'; // Ensure this matches your logic filename
import 'word_reveal_screen.dart';
import 'dart:async';

class VotingScreen extends StatefulWidget {
  final List<Player> players;
  final dynamic category;
  final int imposterCount;
  final int timerMinutes;

  const VotingScreen({
    super.key,
    required this.players,
    required this.category, // Required for Play Again to work
    required this.imposterCount,
    required this.timerMinutes,
  });

  @override
  _VotingScreenState createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  Player? selectedPlayer;
  bool isAnimating = false;
  bool revealed = false;

  List<Player> get realImposters =>
      widget.players.where((p) => p.isImposter).toList();

  void _startRevealSequence() {
    if (selectedPlayer == null) return;
    setState(() => isAnimating = true);

    Timer(const Duration(seconds: 2), () {
      setState(() {
        isAnimating = false;
        revealed = true;
      });
    });
  }

  void _playAgain() {
    // 1. Re-run the engine logic to assign NEW roles and a NEW word
    GameEngine.setupGame(widget.players, widget.category, widget.imposterCount);

    // 2. Navigate back to Reveal Screen to start the new round
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => WordRevealScreen(
          players: widget.players,
          timerMinutes: widget.timerMinutes,
          // Make sure WordRevealScreen also accepts these if you want to loop forever
          category: widget.category,
          imposterCount: widget.imposterCount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1E),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  Expanded(child: _buildPlayerList()),
                  if (selectedPlayer != null && !revealed) _buildRevealButton(),
                  if (revealed) _buildFinalResult(),
                ],
              ),
            ),
          ),
          if (isAnimating) _buildSuspenseOverlay(),
        ],
      ),
    );
  }

  // ... (Keep your _buildHeader and _buildPlayerList exactly as they are) ...

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          revealed ? "THE VERDICT" : "THE TRIAL",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        Container(height: 2, width: 60, color: Colors.redAccent),
      ],
    );
  }

  Widget _buildPlayerList() {
    return ListView.builder(
      itemCount: widget.players.length,
      itemBuilder: (context, i) {
        final p = widget.players[i];
        final isSelected = selectedPlayer == p;
        return GestureDetector(
          onTap: revealed ? null : () => setState(() => selectedPlayer = p),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.redAccent.withOpacity(0.2)
                  : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: isSelected ? Colors.redAccent : Colors.white10,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: isSelected
                      ? Colors.redAccent
                      : Colors.white24,
                  child: Text(
                    p.name[0],
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 15),
                Text(
                  p.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (revealed && p.isImposter)
                  const Icon(Icons.search, color: Colors.redAccent),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRevealButton() {
    return ElevatedButton(
      onPressed: _startRevealSequence,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.redAccent,
        minimumSize: const Size(double.infinity, 65),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: Text("EXPOSE ${selectedPlayer!.name.toUpperCase()}"),
    );
  }

  Widget _buildFinalResult() {
    bool caught = selectedPlayer!.isImposter;
    String imposterNames = realImposters.map((p) => p.name).join(", ");

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: caught
                ? Colors.green.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: caught ? Colors.green : Colors.red),
          ),
          child: Column(
            children: [
              Icon(
                caught ? Icons.verified : Icons.gpp_bad,
                size: 50,
                color: caught ? Colors.green : Colors.red,
              ),
              const SizedBox(height: 10),
              Text(
                caught ? "IMPOSTER CAUGHT!" : "INNOCENT KILLED!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: caught ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                caught
                    ? "${selectedPlayer!.name} was the liar."
                    : "The real imposter was: $imposterNames",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: const Text(
                  "NEW GAME",
                  style: TextStyle(color: Colors.white54),
                ),
              ),
            ),
            Expanded(
              child: ElevatedButton(
                onPressed: _playAgain,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigoAccent,
                ),
                child: const Text(
                  "PLAY AGAIN",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel(); // Kill the timer if the screen is closed
    super.dispose();
  }

  int _countdown = 3;
  late Timer _countdownTimer;

  void _start_RevealSequence() {
    if (selectedPlayer == null) return;

    setState(() {
      _countdown = 3; // Reset countdown to 3
      isAnimating = true;
    });

    // Start a timer that ticks every 1 second
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 1) {
        setState(() {
          _countdown--;
        });
      } else {
        // When it hits 0, stop the timer and show the result
        timer.cancel();
        setState(() {
          isAnimating = false;
          revealed = true;
        });
      }
    });
  }

  Widget _buildSuspenseOverlay() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black.withOpacity(
        0.95,
      ), // Slightly see-through for a ghost effect
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Pulsing Red Light Effect
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0.5, end: 1.0),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            builder: (context, double value, child) {
              return Transform.scale(
                scale: value,
                child: Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.redAccent.withOpacity(
                          0.5 * (1 - value + 0.5),
                        ),
                        blurRadius: 50,
                        spreadRadius: 20,
                      ),
                    ],
                  ),
                  child: Text(
                    "$_countdown",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 100,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 50),
          // Glitchy Suspense Text
          const Text(
            "WERE THEY THE IMPOSTER?",
            style: TextStyle(
              color: Colors.redAccent,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 8,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "THE VOTE IS FINAL...",
            style: TextStyle(
              color: Colors.white24,
              fontSize: 14,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}
