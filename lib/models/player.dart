class Player {
  final String id;
  String name;
  String? secretWord;
  bool isImposter;

  Player({
    required this.id,
    this.name = '',
    this.isImposter = false,
    this.secretWord = '',
  });
}
