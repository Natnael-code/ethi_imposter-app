// lib/game_logic.dart

class GameLogic {
  // 1. The Word Bank
  final List<Map<String, String>> _wordPairs = [
    {"civilian": "Shiro (ሽሮ)", "imposter": "Misir (ምስር)"},
    {"civilian": "Piasa (ፒያሳ)", "imposter": "Megenagna (መገናኛ)"},
    {"civilian": "Lada (ላዳ)", "imposter": "Ride (ራይድ)"},
  ];

  // 2. State variables
  String? currentCivilianWord;
  String? currentImposterWord;
  int? imposterIndex;

  // 3. Logic to start a new round
  void setupNewRound(int totalPlayers) {
    // Pick a random word pair
    var randomPair = (_wordPairs..shuffle()).first;
    currentCivilianWord = randomPair['civilian'];
    currentImposterWord = randomPair['imposter'];

    // Pick a random player to be the imposter (0 to totalPlayers-1)
    imposterIndex = (Iterable.generate(totalPlayers).toList()..shuffle()).first;
  }
}
