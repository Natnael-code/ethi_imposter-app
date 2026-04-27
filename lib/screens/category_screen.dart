import 'package:flutter/material.dart';
import '../models/player.dart';
import '../data/categories.dart';
import '../data/game_data.dart';
import '../game_logic.dart';
import './word_reveal_screen.dart';
import '../widgets/category_card.dart';
import 'dart:math'; // Added for random logic

class CategoryScreen extends StatefulWidget {
  final List<Player> players;
  const CategoryScreen({super.key, required this.players});

  @override
  _CategoryScreenState createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late List<Category> categories;
  int imposterCount = 1;
  int gameTimeMinutes = 5;
  bool isRandomImposter = false; // New State

  final Color bgNavyGreen = const Color(0xFF1B2420);
  final Color clayColor = const Color(0xFFD4A373);
  final Color sageGreen = const Color(0xFFCCD5AE);

  @override
  void initState() {
    super.initState();
    categories = GameData.allCategories;
    for (var category in categories) {
      category.selected = false;
    }
  }

  void _startGame() {
    final selectedList = categories.where((c) => c.selected).toList();
    if (selectedList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select at least one category!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // 1. RANDOM LOGIC
    int finalImposterCount = imposterCount;
    if (isRandomImposter) {
      // Pick random between 1 and (Players - 2), max 3 for balance
      int maxPossible = min(widget.players.length - 2, 3);
      finalImposterCount = Random().nextInt(maxPossible) + 1;
    }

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

    GameEngine.setupGame(widget.players, mixedCategory, finalImposterCount);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WordRevealScreen(
          players: widget.players,
          category: mixedCategory,
          timerMinutes: gameTimeMinutes,
          imposterCount: finalImposterCount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgNavyGreen,
      appBar: AppBar(
        title: const Text(
          'MATCH SETTINGS',
          style: TextStyle(
            letterSpacing: 3,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader("GAME RULES"),
                  const SizedBox(height: 12),

                  // Settings Dashboard
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      children: [
                        // RANDOM MODE TOGGLE
                        _buildToggleControl(
                          label: "UNKNOWN IMPOSTER COUNT",
                          subtitle:
                              "The game picks 1-${min(widget.players.length - 2, 3)} imposters secretly.",
                          value: isRandomImposter,
                          onChanged: (val) =>
                              setState(() => isRandomImposter = val),
                        ),
                        const Divider(color: Colors.white10, height: 30),

                        // IMPOSTER COUNT (Disabled if Random is ON)
                        Opacity(
                          opacity: isRandomImposter ? 0.3 : 1.0,
                          child: _buildSettingControl(
                            label: "FIXED IMPOSTERS",
                            value: isRandomImposter ? "?" : "$imposterCount",
                            icon: Icons.security_rounded,
                            color: clayColor,
                            onDecrement: isRandomImposter
                                ? null
                                : () => setState(() {
                                    if (imposterCount > 1) imposterCount--;
                                  }),
                            onIncrement: isRandomImposter
                                ? null
                                : () => setState(() {
                                    if (imposterCount <
                                            widget.players.length - 2 &&
                                        imposterCount < 4) {
                                      imposterCount++;
                                    }
                                  }),
                          ),
                        ),
                        const Divider(color: Colors.white10, height: 30),

                        _buildSettingControl(
                          label: "DISCUSSION TIME",
                          value: "$gameTimeMinutes:00",
                          icon: Icons.access_time_filled_rounded,
                          color: sageGreen,
                          onDecrement: () => setState(() {
                            if (gameTimeMinutes > 1) gameTimeMinutes--;
                          }),
                          onIncrement: () => setState(() {
                            if (gameTimeMinutes < 15) gameTimeMinutes++;
                          }),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                  _buildSectionHeader("PACK SELECTION"),
                  const SizedBox(height: 12),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.1,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                    itemBuilder: (ctx, i) => CategoryCard(
                      category: categories[i],
                      isSelected: categories[i].selected,
                      onTap: () => setState(
                        () => categories[i].selected = !categories[i].selected,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          _buildStartButton(),
        ],
      ),
    );
  }

  Widget _buildToggleControl({
    required String label,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white38, fontSize: 10),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: clayColor,
          activeTrackColor: clayColor.withOpacity(0.3),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        color: sageGreen,
        fontWeight: FontWeight.w800,
        fontSize: 12,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildSettingControl({
    required String label,
    required String value,
    required VoidCallback? onDecrement,
    required VoidCallback? onIncrement,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const Spacer(),
        _counterBtn(Icons.remove, onDecrement),
        const SizedBox(width: 12),
        _counterBtn(Icons.add, onIncrement),
      ],
    );
  }

  Widget _counterBtn(IconData icon, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        width: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white10),
        ),
        child: Icon(
          icon,
          color: onTap == null ? Colors.white24 : Colors.white,
          size: 18,
        ),
      ),
    );
  }

  Widget _buildStartButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      color: bgNavyGreen,
      child: ElevatedButton(
        onPressed: _startGame,
        style: ElevatedButton.styleFrom(
          backgroundColor: clayColor,
          foregroundColor: bgNavyGreen,
          minimumSize: const Size(double.infinity, 65),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text(
          "INITIATE GAME",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}
