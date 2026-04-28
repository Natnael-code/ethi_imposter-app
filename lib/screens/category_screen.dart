import 'package:flutter/material.dart';
import '../models/player.dart';
import '../data/categories.dart';
import '../data/game_data.dart';
import '../game_logic.dart';
import './word_reveal_screen.dart';
import 'dart:math';
import 'dart:ui'; // Added for the blur effect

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
  bool isRandomImposter = false;

  final Color screenBgColor = const Color(0xFF0D1117);
  final Color cardBgColor = const Color(0xFF161B22);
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

  bool _isPremium(String name) {
    List<String> premiumNames = [
      'Celebrities',
      'Cities',
      'Countries',
      'Body & Health'
    ];
    return premiumNames.contains(name);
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

    int finalImposterCount = imposterCount;
    if (isRandomImposter) {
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
    int selectedCount = categories.where((c) => c.selected).length;

    return Scaffold(
      backgroundColor: screenBgColor,
      appBar: AppBar(
        // EDIT 6: Made back button visible with specific color
        iconTheme: const IconThemeData(color: Color(0xFFD4A373)),
        title: const Text(
          'CATEGORY SELECTION',
          style: TextStyle(
            letterSpacing: 1,
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: Colors.white,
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
                  const SizedBox(height: 10),

                  // EDIT 1: Removed Premium/Upgrade Header

                  _buildSectionHeader("GAME RULES"),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      children: [
                        _buildToggleControl(
                          label: "UNKNOWN IMPOSTER COUNT",
                          subtitle:
                              "The game picks 1-${min(widget.players.length - 2, 3)} imposters secretly.",
                          value: isRandomImposter,
                          onChanged: (val) =>
                              setState(() => isRandomImposter = val),
                        ),
                        const Divider(color: Colors.white10, height: 30),
                        Opacity(
                          opacity: isRandomImposter ? 0.3 : 1.0,
                          child: _buildSettingControl(
                            label: "FIXED IMPOSTERS",
                            value: isRandomImposter ? "?" : "$imposterCount",
                            icon: Icons.security_rounded,
                            color: clayColor,
                            onDecrement: isRandomImposter
                                ? null
                                : () => setState(() =>
                                    imposterCount > 1 ? imposterCount-- : null),
                            onIncrement: isRandomImposter
                                ? null
                                : () => setState(() =>
                                    imposterCount < 4 ? imposterCount++ : null),
                          ),
                        ),
                        const Divider(color: Colors.white10, height: 30),
                        _buildSettingControl(
                          label: "DISCUSSION TIME",
                          value: "$gameTimeMinutes:00",
                          icon: Icons.access_time_filled_rounded,
                          color: sageGreen,
                          onDecrement: () => setState(() =>
                              gameTimeMinutes > 1 ? gameTimeMinutes-- : null),
                          onIncrement: () => setState(() =>
                              gameTimeMinutes < 15 ? gameTimeMinutes++ : null),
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
                      childAspectRatio: 0.95, // Adjusted for big icons
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemBuilder: (ctx, i) => _buildCategoryCard(categories[i]),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          _buildBottomButton(selectedCount),
        ],
      ),
    );
  }

  // EDIT 2, 3, 4: Updated card logic
  Widget _buildCategoryCard(Category category) {
    bool isSelected = category.selected;

    // Professional Designer Palette
    const Color normalWhiteBox = Colors.white; // The "White King" base
    const Color selectedColor = Colors.redAccent;

    return GestureDetector(
      onTap: () => setState(() => category.selected = !category.selected),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),

          // NORMAL: Soft White Glass | SELECTED: Sharp Red Glass
          color: isSelected
              ? selectedColor.withOpacity(0.15)
              : const Color.fromARGB(255, 212, 163, 115).withOpacity(0.1),

          // BORDER: Sharp Red vs Subtle White
          border: Border.all(
            color: isSelected ? selectedColor : normalWhiteBox.withOpacity(0.2),
            width: isSelected ? 2.5 : 1.2,
          ),

          // GLOW EFFECT (The "Hover" vibe)
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? selectedColor.withOpacity(0.3)
                  : normalWhiteBox.withOpacity(0.05),
              blurRadius: isSelected ? 20 : 10,
              spreadRadius: isSelected ? 2 : 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Center Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    category.name.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                      letterSpacing: 1.5,
                      // Adding a tiny shadow to text makes it pop off the glass
                      shadows: [
                        if (isSelected)
                          const Shadow(color: Colors.black26, blurRadius: 5)
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  // Big Emoji
                  Text(
                    category.emoji,
                    style: const TextStyle(
                        fontSize: 48), // Slightly larger for impact
                  ),
                ],
              ),
            ),

            // Red Selection Checkmark (Top Left)
            if (isSelected)
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: selectedColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 4)
                    ],
                  ),
                  child: const Icon(Icons.check, size: 14, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // EDIT 5: Shortened button text
  Widget _buildBottomButton(int count) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [screenBgColor.withOpacity(0), screenBgColor],
        ),
      ),
      child: ElevatedButton(
        onPressed: count > 0 ? _startGame : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.white10,
          minimumSize: const Size(double.infinity, 60),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Text(
          count > 0 ? "START WITH $count PACKS" : "SELECT PACKS",
          style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
      ),
    );
  }

  Widget _buildToggleControl(
      {required String label,
      required String subtitle,
      required bool value,
      required Function(bool) onChanged}) {
    return Row(
      children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
          Text(subtitle,
              style: const TextStyle(color: Colors.white38, fontSize: 10)),
        ])),
        Switch(
            value: value,
            onChanged: onChanged,
            activeColor: clayColor,
            activeTrackColor: clayColor.withOpacity(0.3)),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title,
        style: TextStyle(
            color: sageGreen,
            fontWeight: FontWeight.w800,
            fontSize: 12,
            letterSpacing: 1.5));
  }

  Widget _buildSettingControl(
      {required String label,
      required String value,
      required VoidCallback? onDecrement,
      required VoidCallback? onIncrement,
      required IconData icon,
      required Color color}) {
    return Row(
      children: [
        Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: color, size: 22)),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900)),
        ]),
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
            border: Border.all(color: Colors.white10)),
        child: Icon(icon,
            color: onTap == null ? Colors.white24 : Colors.white, size: 18),
      ),
    );
  }
}
