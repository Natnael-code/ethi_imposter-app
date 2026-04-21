class Category {
  final String id;
  final String name;
  final int wordCount; // The number (e.g., 77)
  final String emoji;
  final List<String> words; // The actual list of strings
  bool selected;

  Category({
    required this.id,
    required this.name,
    required this.wordCount,
    required this.emoji,
    required this.words,
    this.selected = false,
  });
}
