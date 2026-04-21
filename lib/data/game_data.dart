import 'dart:math';
import '../models/player.dart';
import 'categories.dart';

class GameEngine {
  // Changed GameCategory to Category to match your model
  static void assignRoles(
    List<Player> players,
    Category selectedCategory,
    int imposterCount,
  ) {
    // 1. Safety check: make sure we have words to pick from
    if (selectedCategory.words.length < 2) return;

    // 2. Pick two random words
    var words = List.from(selectedCategory.words)..shuffle();
    String civilianWord = words[0];
    String imposterWord = words[1];

    // 3. Shuffling the players list to pick random imposters
    players.shuffle();

    for (int i = 0; i < players.length; i++) {
      if (i < imposterCount) {
        players[i].isImposter = true;
        players[i].secretWord = imposterWord;
      } else {
        players[i].isImposter = false;
        players[i].secretWord = civilianWord;
      }
    }
  }
}
