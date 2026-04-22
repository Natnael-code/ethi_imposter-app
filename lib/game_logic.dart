import 'dart:math';
import '../models/player.dart';
import '../data/categories.dart';

class GameEngine {
  static void setupGame(
    List<Player> players,
    Category category,
    int imposterCount,
  ) {
    // 1. Reset all players to clean state
    for (var p in players) {
      p.isImposter = false;
      p.secretWord = '';
    }

    // 2. Pick words from the list
    if (category.words.length < 2) return;
    var wordList = List.from(category.words)..shuffle();
    String civilianWord = wordList[0];
    String imposterWord = wordList[1]; // Or use "???" if you want harder mode

    // 3. Select random indices for Imposters
    var random = Random();
    List<int> indices = Iterable<int>.generate(players.length).toList();
    indices.shuffle();

    // 4. Assign Imposters
    for (int i = 0; i < imposterCount; i++) {
      int imposterIdx = indices[i];
      players[imposterIdx].isImposter = true;
      players[imposterIdx].secretWord = imposterWord;
    }

    // 5. Assign Civilians
    for (var p in players) {
      if (!p.isImposter) {
        p.secretWord = civilianWord;
      }
    }
  }
}
