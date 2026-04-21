import 'dart:math';
import '../models/player.dart';
import '../data/categories.dart';

class GameEngine {
  // This is the core logic that assigns words and imposters
  static void setupGame(
    List<Player> players,
    Category category,
    int imposterCount,
  ) {
    // 1. Reset all players
    for (var p in players) {
      p.isImposter = false;
      p.secretWord = '';
    }

    // 2. Pick the words (Civ vs Imp)
    var wordList = List.from(category.words)..shuffle();
    String civilianWord = wordList[0];
    String imposterWord = wordList.length > 1 ? wordList[1] : "???";

    // 3. Randomly assign Imposters
    var random = Random();
    List<int> indices = Iterable<int>.generate(players.length).toList();
    indices.shuffle();

    for (int i = 0; i < imposterCount; i++) {
      int imposterIdx = indices[i];
      players[imposterIdx].isImposter = true;
      players[imposterIdx].secretWord = imposterWord;
    }

    // 4. Assign Civilian words to the rest
    for (var p in players) {
      if (!p.isImposter) {
        p.secretWord = civilianWord;
      }
    }
  }
}
