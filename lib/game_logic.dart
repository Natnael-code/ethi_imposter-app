import 'dart:math';
import '../models/player.dart';
import '../data/categories.dart';

class GameEngine {
  static void setupGame(
    List<Player> players,
    Category category,
    int imposterCount,
  ) {
    // A fresh random instance for every game setup
    final random = Random();

    // 1. SELECT WORDS RANDOMLY
    // We shuffle the source list every time so wordList[0] is never the same twice
    if (category.words.length < 2) return;
    List<String> wordList = List.from(category.words)..shuffle(random);

    String civilianWord = wordList[0];
    // Option: Use wordList[1] for an Undercover mode, or "???" for a true Imposter mode
    String imposterWord = "???";

    // 2. RESET STATE
    for (var p in players) {
      p.isImposter = false;
      p.secretWord = civilianWord; // Default everyone to civilian
    }

    // 3. CHOOSE IMPOSTERS TOTALLY RANDOMLY
    // Generate a list of indices [0, 1, 2, ..., n]
    List<int> indices = List.generate(players.length, (i) => i);

    // Shuffle the indices using the fresh random seed
    indices.shuffle(random);

    // 4. ASSIGN IMPOSTERS
    // Since the indices are shuffled, the first 'n' are purely random
    for (int i = 0; i < imposterCount; i++) {
      int imposterIdx = indices[i];
      players[imposterIdx].isImposter = true;
      players[imposterIdx].secretWord = imposterWord;
    }
  }
}
