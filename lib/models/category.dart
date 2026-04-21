class Category {
  final String id;
  final String name;
  final int words;
  final String emoji;
  bool selected;

  Category({
    required this.id,
    required this.name,
    required this.words,
    required this.emoji,
    this.selected = false,
  });
}