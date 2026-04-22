import 'package:flutter/material.dart';
import '../models/player.dart';
import '../data/categories.dart';
import '../data/game_data.dart';
import '../game_logic.dart';
import './word_reveal_screen.dart';
import '../widgets/category_card.dart';

class CategoryScreen extends StatefulWidget {
  final List<Player> players;
  const CategoryScreen({super.key, required this.players});

  @override
  _CategoryScreenState createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  // Use the list from our GameData file
  late List<Category> categories;
  int imposterCount = 1;
  int gameTimeMinutes = 5;

  @override
  void initState() {
    super.initState();
    // Load categories from the central data file
    categories = GameData.allCategories;
  }

  void _startGame() {
    final selectedList = categories.where((c) => c.selected).toList();
    if (selectedList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one category!')),
      );
      return;
    }

    // Combine words from all selected categories
    List<String> combinedWords = [];
    for (var cat in selectedList) {
      combinedWords.addAll(cat.words);
    }

    final mixedCategory = Category(
      id: 'mixed',
      name: 'Mixed Pack',
      emoji: '🎲',
      words: combinedWords,
      wordCount: combinedWords.length,
    );

    // Call the logic engine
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

  // Your existing _buildVerticalSetting widget here...
  Widget _buildVerticalSetting({
    required String label,
    required String value,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
    required IconData icon,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.blue),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Row(
          children: [
            IconButton(
              onPressed: onDecrement,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text(value),
            IconButton(
              onPressed: onIncrement,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Game Setup')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Settings Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    _buildVerticalSetting(
                      label: "Imposters",
                      value: "$imposterCount",
                      icon: Icons.person_search,
                      onDecrement: () => setState(() {
                        if (imposterCount > 1) imposterCount--;
                      }),
                      onIncrement: () => setState(() {
                        if (imposterCount < 3) imposterCount++;
                      }),
                    ),
                    const Divider(),
                    _buildVerticalSetting(
                      label: "Time",
                      value: "$gameTimeMinutes Min",
                      icon: Icons.timer,
                      onDecrement: () => setState(() {
                        if (gameTimeMinutes > 1) gameTimeMinutes--;
                      }),
                      onIncrement: () => setState(() {
                        if (gameTimeMinutes < 60) gameTimeMinutes++;
                      }),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.5,
              ),
              itemBuilder: (ctx, i) => CategoryCard(
                category: categories[i],
                isSelected: categories[i].selected,
                onTap: () => setState(
                  () => categories[i].selected = !categories[i].selected,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _startGame,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
              ),
              child: const Text("START GAME"),
            ),
          ],
        ),
      ),
    );
  }
}
