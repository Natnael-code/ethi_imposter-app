import 'package:flutter/material.dart';
import '../models/player.dart';
import '../data/categories.dart';
import './voting_screen.dart';
import 'dart:async';

class WordRevealScreen extends StatefulWidget {
  final List<Player> players;
  final Category category;
  final int timerMinutes;

  const WordRevealScreen({
    super.key,
    required this.players,
    required this.category,
    required this.timerMinutes,
  });

  @override
  _WordRevealScreenState createState() => _WordRevealScreenState();
}

class _WordRevealScreenState extends State<WordRevealScreen> {
  int currentIndex = 0;
  bool showWord = false;
  int _secondsRemaining = 0;
  Timer? _timer;
  bool _gameStarted = false; // Set to true when players finish revealing words

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.timerMinutes * 60;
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
      MaterialPageRoute(builder: (_) => VotingScreen(players: widget.players)),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _nextPlayer() {
    if (currentIndex < widget.players.length - 1) {
      setState(() {
        currentIndex++;
        showWord = false;
      });
    } else {
      // All players have seen their words, start the timer!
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
    // UI IF THE TIMER IS RUNNING
    if (_gameStarted) {
      return Scaffold(
        backgroundColor: Colors.black87,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "TIME REMAINING",
                style: TextStyle(color: Colors.white70, fontSize: 18),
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
              const SizedBox(height: 40),
              const Text(
                "Discuss with your friends!",
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
              const SizedBox(height: 50),
              ElevatedButton(
                onPressed: _goToVoting,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                ),
                child: const Text(
                  "VOTE NOW",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // UI FOR WORD REVEAL (BEFORE TIMER)
    final currentPlayer = widget.players[currentIndex];
    return Scaffold(
      backgroundColor: Colors.deepPurple[900],
      appBar: AppBar(
        title: Text("Reveal: ${currentPlayer.name}"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Pass the phone to",
              style: TextStyle(color: Colors.white70, fontSize: 18),
            ),
            Text(
              currentPlayer.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            GestureDetector(
              onTap: () => setState(() => showWord = true),
              child: Container(
                width: 300,
                height: 200,
                decoration: BoxDecoration(
                  color: showWord ? Colors.white : Colors.black45,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white24),
                ),
                child: Center(
                  child: showWord
                      ? Text(
                          currentPlayer.isImposter
                              ? "🕵️\nYOU ARE THE\nIMPOSTER"
                              : "WORD:\n${currentPlayer.secretWord}",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            color: currentPlayer.isImposter
                                ? Colors.red
                                : Colors.blue[900],
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : const Text(
                          "TAP TO REVEAL",
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 18,
                            letterSpacing: 2,
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            if (showWord)
              ElevatedButton(
                onPressed: _nextPlayer,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  currentIndex < widget.players.length - 1
                      ? "I'VE MEMORIZED IT"
                      : "START DISCUSSION",
                ),
              ),
          ],
        ),
      ),
    );
  }
}
