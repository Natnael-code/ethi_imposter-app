import 'package:flutter/material.dart';
import '../models/player.dart';
import '../data/categories.dart';
import './voting_screen.dart';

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

  void _nextPlayer() {
    if (currentIndex < widget.players.length - 1) {
      setState(() {
        currentIndex++;
        showWord = false;
      });
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VotingScreen(players: widget.players),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPlayer = widget.players[currentIndex];

    return Scaffold(
      backgroundColor: Colors.deepPurple[900],
      appBar: AppBar(title: Text(currentPlayer.name)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => setState(() => showWord = true),
              child: Container(
                width: 280,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: showWord
                      ? Text(
                          currentPlayer.isImposter
                              ? "❌ IMPOSTER"
                              : "WORD: ${currentPlayer.secretWord}",
                          style: TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : Text(
                          "Tap to reveal",
                          style: TextStyle(color: Colors.white54),
                        ),
                ),
              ),
            ),
            SizedBox(height: 20),
            if (showWord)
              ElevatedButton(onPressed: _nextPlayer, child: Text("Next")),
          ],
        ),
      ),
    );
  }
}
