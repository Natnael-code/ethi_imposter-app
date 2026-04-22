import 'dart:math';
import 'package:flutter/material.dart';
import '../models/player.dart';
import '../data/categories.dart';
import '../game_logic.dart';
import '../widgets/category_card.dart';
import 'word_reveal_screen.dart';

class CategoryScreen extends StatefulWidget {
  final List<Player> players;
  const CategoryScreen({super.key, required this.players});

  @override
  _CategoryScreenState createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late List<Category> categories;
  int imposterCount = 1;
  int gameTimeMinutes = 5; // Default to 5 minutes

  @override
  void initState() {
    super.initState();
    // 10 Categories as requested
    categories = [
      Category(
        id: 'sport',
        name: 'Sport',
        wordCount: 50,
        emoji: '⚽',
        words: ['Football', 'Tennis', 'Basketball', 'Swimming', 'Boxing'],
      ),
      Category(
        id: 'country',
        name: 'Country',
        wordCount: 195,
        emoji: '🌍',
        words: ['Ethiopia', 'Japan', 'Brazil', 'Canada', 'France'],
      ),
      Category(
        id: 'film',
        name: 'Film',
        wordCount: 60,
        emoji: '🎬',
        words: ['Inception', 'Shutter Island', 'The Matrix', 'Titanic'],
      ),
      Category(
        id: 'uni',
        name: 'University',
        wordCount: 40,
        emoji: '🎓',
        words: ['Dire Dawa Uni', 'AAU', 'MIT', 'Harvard'],
      ),
      Category(
        id: 'artist',
        name: 'Artist',
        wordCount: 45,
        emoji: '🎨',
        words: ['The Weeknd', 'Drake', 'Teddy Afro', 'Abel Kila'],
      ),
      Category(
        id: 'food',
        name: 'Food',
        wordCount: 80,
        emoji: '🍔',
        words: ['Injera', 'Pizza', 'Shiro', 'Burger', 'Doro Wat'],
      ),
      Category(
        id: 'school',
        name: 'School',
        wordCount: 30,
        emoji: '🏫',
        words: ['Pen', 'Blackboard', 'Teacher', 'Notebook'],
      ),
      Category(
        id: 'animal',
        name: 'Animal',
        wordCount: 77,
        emoji: '🐶',
        words: ['Lion', 'Cat', 'Dog', 'Elephant', 'Giraffe'],
      ),
      Category(
        id: 'holiday',
        name: 'Holiday',
        wordCount: 25,
        emoji: '🏖️',
        words: ['Christmas', 'Eid', 'Easter', 'New Year'],
      ),
      Category(
        id: 'anime',
        name: 'Anime',
        wordCount: 55,
        emoji: '⚔️',
        words: ['One Punch Man', 'Naruto', 'Demon Slayer', 'Death Note'],
      ),
      Category(
        id: 'work',
        name: 'Work',
        wordCount: 40,
        emoji: '💼',
        words: ['Laptop', 'Meeting', 'Salary', 'Office'],
      ),
    ];
  }

  void _startGame() {
    final selectedList = categories.where((c) => c.selected).toList();
    if (selectedList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one category!')),
      );
      return;
    }

    // COMBINE ALL WORDS from all selected categories into one list
    List<String> combinedWords = [];
    for (var cat in selectedList) {
      combinedWords.addAll(cat.words);
    }

    // Create a virtual "Mixed" category for the game logic
    // 2. Create a "Mixed" category to pass to the logic
    final mixedCategory = Category(
      id: 'mixed',
      name: 'Mixed Pack',
      emoji: '🎲',
      words: combinedWords,
      wordCount: combinedWords.length, // Add this line to fix the red error!
    );

    // Set up game with the pooled words
    GameEngine.setupGame(widget.players, mixedCategory, imposterCount);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WordRevealScreen(
          players: widget.players,
          category: mixedCategory,
          timerMinutes: gameTimeMinutes,
        ),
      ),
    );
  }

  Widget _buildVerticalSetting({
    required String label,
    required String value,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.blue, size: 24),
              const SizedBox(width: 12),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                onPressed: onDecrement,
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.redAccent,
                ),
              ),
              Container(
                width: 85,
                alignment: Alignment.center,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: onIncrement,
                icon: const Icon(Icons.add_circle_outline, color: Colors.green),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Match Setup')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Game Rules",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 10),

            // SETTINGS BOX
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.blue.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildVerticalSetting(
                    label: "Imposters",
                    value: "$imposterCount",
                    icon: Icons.person_search,
                    onDecrement: () {
                      if (imposterCount > 1) setState(() => imposterCount--);
                    },
                    onIncrement: () {
                      if (imposterCount < 3) setState(() => imposterCount++);
                    },
                  ),
                  const Divider(),
                  _buildVerticalSetting(
                    label: "Time Limit",
                    value: gameTimeMinutes >= 60
                        ? "1 Hour"
                        : "$gameTimeMinutes Min",
                    icon: Icons.timer_outlined,
                    onDecrement: () {
                      if (gameTimeMinutes > 1)
                        setState(() => gameTimeMinutes--);
                    },
                    onIncrement: () {
                      if (gameTimeMinutes < 60)
                        setState(() => gameTimeMinutes++);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
            const Text(
              "Select Categories",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Text(
              "You can select multiple to mix words",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 12),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
              ),
              itemBuilder: (ctx, i) => CategoryCard(
                category: categories[i],
                isSelected: categories[i].selected,
                onTap: () {
                  setState(() {
                    categories[i].selected = !categories[i].selected;
                  });
                },
              ),
            ),

            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _startGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
              ),
              child: const Text(
                "START GAME",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
