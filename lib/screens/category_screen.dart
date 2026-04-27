import 'package:flutter/material.dart';
import '../models/player.dart';
import '../data/categories.dart';
import '../data/game_data.dart';
import '../game_logic.dart';
import './word_reveal_screen.dart';
import 'dart:math';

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
    List<String> premiumNames = ['Celebrities', 'Cities', 'Countries', 'Body & Health'];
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

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Unlock Premium Categories", style: TextStyle(color: Colors.white, fontSize: 12)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFFF4D03F), Color(0xFFF39C12)]),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text("UPGRADE 💎", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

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
                          subtitle: "The game picks 1-${min(widget.players.length - 2, 3)} imposters secretly.",
                          value: isRandomImposter,
                          onChanged: (val) => setState(() => isRandomImposter = val),
                        ),
                        const Divider(color: Colors.white10, height: 30),
                        Opacity(
                          opacity: isRandomImposter ? 0.3 : 1.0,
                          child: _buildSettingControl(
                            label: "FIXED IMPOSTERS",
                            value: isRandomImposter ? "?" : "$imposterCount",
                            icon: Icons.security_rounded,
                            color: clayColor,
                            onDecrement: isRandomImposter ? null : () => setState(() => imposterCount > 1 ? imposterCount-- : null),
                            onIncrement: isRandomImposter ? null : () => setState(() => imposterCount < 4 ? imposterCount++ : null),
                          ),
                        ),
                        const Divider(color: Colors.white10, height: 30),
                        _buildSettingControl(
                          label: "DISCUSSION TIME",
                          value: "$gameTimeMinutes:00",
                          icon: Icons.access_time_filled_rounded,
                          color: sageGreen,
                          onDecrement: () => setState(() => gameTimeMinutes > 1 ? gameTimeMinutes-- : null),
                          onIncrement: () => setState(() => gameTimeMinutes < 15 ? gameTimeMinutes++ : null),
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
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.9,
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

  /// ✅ UPDATED: ALL CARDS USE SAME GRADIENT
  Widget _buildCategoryCard(Category category) {
    bool isSelected = category.selected;
    bool isPremium = _isPremium(category.name);

    return GestureDetector(
      onTap: () => setState(() => category.selected = !category.selected),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),

          /// 🔥 NEW GRADIENT (ALL CARDS)
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6A11CB), // Purple
              Color(0xFF00BFA6), // Teal / Greenish-blue
            ],
          ),

          border: isSelected
              ? Border.all(color: Colors.redAccent, width: 3)
              : Border.all(color: Colors.white.withOpacity(0.1), width: 1),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Center(
                    child: CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child: Text(category.emoji, style: const TextStyle(fontSize: 24)),
                    ),
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      "${category.words.length} words",
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            if (isPremium)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.orangeAccent, shape: BoxShape.circle),
                  child: const Icon(Icons.diamond, size: 14, color: Colors.white),
                ),
              ),

            if (isSelected)
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                  child: const Icon(Icons.check, size: 16, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Text(
          count > 0 ? "$count Packs Selected - Done →" : "Select Packs",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildToggleControl({required String label, required String subtitle, required bool value, required Function(bool) onChanged}) {
    return Row(
      children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 10)),
        ])),
        Switch(value: value, onChanged: onChanged, activeColor: clayColor, activeTrackColor: clayColor.withOpacity(0.3)),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title, style: TextStyle(color: sageGreen, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.5));
  }

  Widget _buildSettingControl({required String label, required String value, required VoidCallback? onDecrement, required VoidCallback? onIncrement, required IconData icon, required Color color}) {
    return Row(
      children: [
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: color, size: 22)),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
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
        height: 38, width: 38,
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), shape: BoxShape.circle, border: Border.all(color: Colors.white10)),
        child: Icon(icon, color: onTap == null ? Colors.white24 : Colors.white, size: 18),
      ),
    );
  }
}