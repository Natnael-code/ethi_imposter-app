import 'dart:math';
import 'package:flutter/material.dart';
import '../models/player.dart';
import '../data/categories.dart';
import './voting_screen.dart';

class RevealScreen extends StatefulWidget {
  final List<Player> players;
  final List<Category> categories;
  final int timeLimitMinutes;

  const RevealScreen({
    super.key,
    required this.players,
    required this.categories,
    this.timeLimitMinutes = 2,
  });

  @override
  _RevealScreenState createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen> {
  int currentPlayerIndex = 0;
  bool showWord = false;
  late int imposterIndex;
  String currentWord = '';

  final Map<String, List<String>> categoryWords = {
    'Animal': ['Lion', 'Tiger', 'Elephant'],
    'Fruit': ['Apple', 'Banana', 'Cherry'],
    'Food': ['Pizza', 'Burger', 'Sushi'],
    'Objects': ['Chair', 'Laptop', 'Bottle'],
    'Celebrities': ['Beyoncé', 'Brad Pitt', 'Taylor Swift'],
    'Cities': ['Paris', 'Tokyo', 'New York'],
    'Countries': ['USA', 'Japan', 'France'],
    'Body & Health': ['Running', 'Yoga', 'Gym'],
  };

  @override
  void initState() {
    super.initState();
    imposterIndex = Random().nextInt(widget.players.length);
    _updateWord();
  }

  void _updateWord() {
    final selected = widget.categories.where((c) => c.selected).toList();
    final String catName = selected.isNotEmpty
        ? selected.first.name
        : widget.categories.first.name;
    final list = categoryWords[catName] ?? ['Word'];
    final idx = currentPlayerIndex % list.length;
    currentWord = list[idx];
  }

  void _showNext() {
    if (currentPlayerIndex < widget.players.length - 1) {
      setState(() {
        currentPlayerIndex++;
        showWord = false;
        _updateWord();
      });
    } else {
      // proceed to voting
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VotingScreen(players: [])),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String playerName = widget.players[currentPlayerIndex].name;
    final bool isImpostor = currentPlayerIndex == imposterIndex;
    return Scaffold(
      appBar: AppBar(title: Text('Player ${currentPlayerIndex + 1}')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Visual "card" with car image placeholder
              Container(
                width: 260,
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.black87,
                  image: DecorationImage(
                    image: NetworkImage(
                      'https://dummyimage.com/260x180/000/fff.png&text=Car',
                    ), // placeholder
                    fit: BoxFit.cover,
                  ),
                ),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      showWord = true;
                    });
                  },
                  child: Center(
                    child: showWord
                        ? Text(
                            isImpostor ? '❌ You are the Imposter' : currentWord,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : Icon(
                            Icons.directions_car,
                            size: 72,
                            color: Colors.white70,
                          ),
                  ),
                ),
              ),
              SizedBox(height: 14),
              if (!showWord)
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      showWord = true;
                    });
                  },
                  child: Text('Show Word'),
                ),
              SizedBox(height: 8),
              Text(
                isImpostor
                    ? 'You are the Impostor'
                    : (showWord ? playerName : 'Waiting for word...'),
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
              SizedBox(height: 24),
              ElevatedButton(onPressed: _showNext, child: Text('Next Player')),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.deepPurple[900],
    );
  }
}
