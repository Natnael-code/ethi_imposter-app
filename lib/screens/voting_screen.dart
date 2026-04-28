import 'package:flutter/material.dart';
import '../models/player.dart';
import '../game_logic.dart';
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
    required this.category,
    required this.imposterCount,
    required this.timerMinutes,
  });

  @override
  _VotingScreenState createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  List<Player> selectedPlayers = [];
  bool isAnimating = false;
  bool revealed = false;
  int _countdown = 3;
  Timer? _countdownTimer;

  final Color bgNavyGreen = const Color(0xFF1B2420);
  final Color clayColor = const Color(0xFFD4A373);
  final Color sageGreen = const Color(0xFFCCD5AE);

  List<Player> get realImposters =>
      widget.players.where((p) => p.isImposter).toList();

  void _toggleSelection(Player p) {
    if (revealed) return;
    setState(() {
      if (selectedPlayers.contains(p)) {
        selectedPlayers.remove(p);
      } else {
        if (selectedPlayers.length < widget.imposterCount) {
          selectedPlayers.add(p);
        }
      }
    });
  }

  void _startRevealSequence() {
    if (selectedPlayers.length < widget.imposterCount) return;

    setState(() {
      _countdown = 3;
      isAnimating = true;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 1) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
        setState(() {
          isAnimating = false;
          revealed = true;
        });
      }
    });
  }

  void _playAgain() {
    GameEngine.setupGame(widget.players, widget.category, widget.imposterCount);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => WordRevealScreen(
          players: widget.players,
          timerMinutes: widget.timerMinutes,
          category: widget.category,
          imposterCount: widget.imposterCount,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgNavyGreen,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 10),
                  if (!revealed)
                    Text(
                      "Select ${widget.imposterCount} suspects",
                      style: TextStyle(
                        color: sageGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  const SizedBox(height: 20),
                  Expanded(child: _buildPlayerList()),
                  if (selectedPlayers.length == widget.imposterCount &&
                      !revealed)
                    _buildRevealButton(),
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

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          revealed ? "RESULTS" : "VOTING",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          height: 3,
          width: 40,
          decoration: BoxDecoration(
            color: clayColor,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerList() {
    return ListView.builder(
      itemCount: widget.players.length,
      itemBuilder: (context, i) {
        final p = widget.players[i];
        final isSelected = selectedPlayers.contains(p);

        Color cardColor = Colors.white.withOpacity(0.05);
        Color borderColor = Colors.white10;

        if (revealed) {
          // Simple logic: If they are the imposter, they should be Green.
          // If you picked a non-imposter, they show as Red.
          if (p.isImposter) {
            cardColor = Colors.green.withOpacity(0.2);
            borderColor = Colors.green;
          } else if (isSelected && !p.isImposter) {
            cardColor = Colors.redAccent.withOpacity(0.2);
            borderColor = Colors.redAccent;
          }
        } else if (isSelected) {
          cardColor = clayColor.withOpacity(0.2);
          borderColor = clayColor;
        }

        return GestureDetector(
          onTap: () => _toggleSelection(p),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 2),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: isSelected
                      ? (revealed && !p.isImposter
                          ? Colors.redAccent
                          : clayColor)
                      : Colors.white10,
                  child: Text(
                    p.name[0],
                    style: TextStyle(
                      color: isSelected ? bgNavyGreen : Colors.white,
                    ),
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
                // Icon Logic
                if (revealed)
                  Icon(
                    p.isImposter
                        ? Icons.check_circle
                        : (isSelected ? Icons.cancel : null),
                    color: p.isImposter ? Colors.green : Colors.redAccent,
                  ),
                if (!revealed && isSelected)
                  Icon(Icons.check_circle, color: clayColor),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 8,
      ),
      child: const Text(
        "REVEAL IDENTITY",
        style: TextStyle(
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildFinalResult() {
    int caughtCount = selectedPlayers.where((p) => p.isImposter).length;
    bool totalVictory = caughtCount == widget.imposterCount;

    String secretWord =
        widget.players.firstWhere((p) => !p.isImposter).secretWord ?? "Unknown";

    // UPDATED: Create a string of all imposter names
    String imposterNames = realImposters.map((p) => p.name).join(", ");

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF283618),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color:
                  totalVictory ? sageGreen : Colors.redAccent.withOpacity(0.5),
            ),
          ),
          child: Column(
            children: [
              Text(
                totalVictory ? "MISSION ACCOMPLISHED" : "MISSION FAILED",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: totalVictory ? sageGreen : Colors.redAccent,
                  letterSpacing: 2,
                ),
              ),
              const Divider(color: Colors.white10, height: 30),
              const Text(
                "THE SECRET WORD WAS",
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                secretWord.toUpperCase(),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: clayColor,
                ),
              ),
              const SizedBox(height: 10),
              // UPDATED: Show caught count AND names
              Text(
                "You caught $caughtCount/${widget.imposterCount} imposters",
                style: const TextStyle(
                    color: Colors.white70, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              Text(
                "Imposters: $imposterNames",
                style: const TextStyle(color: Colors.white54, fontSize: 12),
                textAlign: TextAlign.center,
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
                  "QUIT",
                  style: TextStyle(
                    color: Colors.white38,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ElevatedButton(
                onPressed: _playAgain,
                style: ElevatedButton.styleFrom(
                  backgroundColor: clayColor,
                  minimumSize: const Size(0, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Text(
                  "PLAY AGAIN",
                  style: TextStyle(
                    color: bgNavyGreen,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSuspenseOverlay() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black.withOpacity(0.9),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "$_countdown",
            style: TextStyle(
              color: clayColor,
              fontSize: 120,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "REVEALING THE IMPOSTER...",
            style: TextStyle(
              color: Colors.redAccent,
              letterSpacing: 4,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
