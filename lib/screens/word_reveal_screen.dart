import 'dart:math';
import 'package:flutter/material.dart';
import '../models/player.dart';
import '../data/categories.dart';
import '../data/game_data.dart';
import './voting_screen.dart';
// ignore: depend_on_referenced_packagesimport 'package:your_app/main.dart'; // adjust if needed

class WordRevealScreen extends StatefulWidget {
  final List<Player> players;
  final GameCategory category;

  WordRevealScreen({required this.players, required this.category});

  @override
  _WordRevealScreenState createState() => _WordRevealScreenState();
}

class _WordRevealScreenState extends State<WordRevealScreen> {
  int currentIndex = 0;
  bool showWord = false;
  late int impostorIndex;

  String get currentWord =>
      widget.category.words[currentIndex % widget.category.words.length];

  @override
  void initState() {
    super.initState();
    impostorIndex = Random().nextInt(widget.players.length);
  }

  void _nextPlayer() {
    if (currentIndex < widget.players.length - 1) {
      setState(() {
        currentIndex++;
        showWord = false;
      });
    } else {
      // go to voting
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
    final bool isImpostor = currentIndex == impostorIndex;

    return Scaffold(
      appBar: AppBar(title: Text('Player ${currentIndex + 1}')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Card-like image with reveal text
            Container(
              width: 260,
              height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.black54,
                image: DecorationImage(
                  image: NetworkImage('https://dummyimage.com/260x180/000/fff.png&text=Car'), // placeholder
                  fit: BoxFit.cover,
                ),
              ),
              child: Center(
                child: showWord
                    ? Text(
                        isImpostor ? "❌ You are the Imposter" : currentWord,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
                      )
                    : Icon(Icons.directions_car, color: Colors.white70, size: 64),
              ),
            ),
            const SizedBox(height: 16),
            if (!showWord)
              ElevatedButton(
                onPressed: () => setState(() => showWord = true),
                child: const Text('Show Word'),
              ),
            const SizedBox(height: 8),
            Text(
              isImpostor ? 'Impostor revealed for ${currentPlayer.name}' : '${currentPlayer.name} revealed',
              style: const TextStyle(fontSize: 16, color: Colors.white),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _nextPlayer,
              child: const Text('Next Player'),
            ),
          ],
        ),
      ),
      backgroundColor: Colors.deepPurple[900],
    );
  }
}