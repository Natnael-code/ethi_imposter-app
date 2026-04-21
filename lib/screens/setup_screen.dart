import 'package:flutter/material.dart';
import '../models/player.dart';
import '../models/category.dart';
import '../widgets/category_card.dart';
import '../widgets/custom_button.dart';
import './reveal_screen.dart';

class SetupScreen extends StatefulWidget {
  @override
  _SetupScreenState createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  List<Player> players = [];
  late List<Category> categories;
  bool timeLimitEnabled = true;
  int timeLimitMinutes = 2;

  @override
  void initState() {
    super.initState();
    // initial 3 players
    players = [
      Player(id: 'p1', name: 'Player 1'),
      Player(id: 'p2', name: 'Player 2'),
      Player(id: 'p3', name: 'Player 3'),
    ];

    categories = [
      Category(id: 'animal', name: 'Animal', words: 77, emoji: '🐶'),
      Category(id: 'fruit', name: 'Fruit', words: 55, emoji: '🍎'),
      Category(id: 'food', name: 'Food', words: 63, emoji: '🍔'),
      Category(id: 'objects', name: 'Objects', words: 78, emoji: '🧰'),
      Category(id: 'celeb', name: 'Celebrities', words: 80, emoji: '🎤'),
      Category(id: 'cities', name: 'Cities', words: 96, emoji: '🏙️'),
      Category(id: 'countries', name: 'Countries', words: 70, emoji: '🌍'),
      Category(id: 'body', name: 'Body & Health', words: 72, emoji: '💪'),
    ];
  }

  void _addPlayer() {
    if (players.length >= 20) return;
    final int nextIndex = players.length + 1;
    setState(() {
      players.add(Player(id: 'p$nextIndex', name: 'Player $nextIndex'));
    });
  }

  void _removePlayer(int index) {
    if (players.length <= 3) return;
    setState(() {
      players.removeAt(index);
    });
  }

  void _toggleCategory(Category c) {
    setState(() {
      c.selected = !c.selected;
    });
  }

  void _showImpostersSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        int impCount = 2;
        bool randomEnabled = true;
        bool showCount = true;
        return StatefulBuilder(
          builder: (ctx2, setStateSB) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Select Imposters', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ListTile(
                    leading: Icon(Icons.swap_horiz),
                    title: Text('Random (1-2)'),
                    trailing: Switch(
                      value: randomEnabled,
                      onChanged: (v) => setStateSB(() => randomEnabled = v),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.visibility),
                    title: Text('Show Imposter Count'),
                    trailing: Switch(
                      value: showCount,
                      onChanged: (v) => setStateSB(() => showCount = v),
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () {
                          if (impCount > 1) setStateSB(() => impCount--);
                        },
                        icon: Icon(Icons.remove_circle_outline),
                      ),
                      SizedBox(width: 16),
                      Text(impCount.toString(), style: TextStyle(fontSize: 28)),
                      SizedBox(width: 16),
                      IconButton(
                        onPressed: () {
                          if (impCount < 4) setStateSB(() => impCount++);
                        },
                        icon: Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {
                      // Save selections if needed
                      Navigator.pop(ctx);
                    },
                    child: Text('Done'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _startGame() {
    final selected = categories.where((c) => c.selected).toList();
    if (players.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please add at least 3 players.')));
      return;
    }
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please select at least one category.')));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RevealScreen(
          players: players,
          categories: selected,
          timeLimitMinutes: timeLimitMinutes,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Game Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Players
            Text('How many players?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text('${players.length} players', style: TextStyle(fontSize: 14, color: Colors.white70)),
            SizedBox(height: 6),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: players.length,
              itemBuilder: (ctx, idx) {
                final p = players[idx];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(Icons.person, color: Colors.blue),
                      SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          onChanged: (val) => p.name = val,
                          controller: TextEditingController(text: p.name),
                          maxLength: 20,
                          decoration: InputDecoration(
                            hintText: 'Player name',
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _removePlayer(idx),
                        icon: Icon(Icons.delete, color: Colors.red),
                      ),
                    ],
                  ),
                );
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: _addPlayer,
                icon: Icon(Icons.add),
                label: Text('Add Player'),
              ),
            ),
            SizedBox(height: 20),
            // Categories
            Text('Categories', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
              ),
              itemBuilder: (context, index) {
                final cat = categories[index];
                return CategoryCard(
                  category: cat,
                  onTap: () => _toggleCategory(cat),
                  isSelected: cat.selected,
                );
              },
            ),
            SizedBox(height: 12),
            // Time Limit
            Text('Time Limit', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SwitchListTile(
              title: Text('Enable Time Limit'),
              value: timeLimitEnabled,
              onChanged: (val) => setState(() => timeLimitEnabled = val),
            ),
            if (timeLimitEnabled)
              Row(
                children: [
                  Expanded(child: Text('Time: ${timeLimitMinutes} Minutes', style: TextStyle(fontSize: 16))),
                  SizedBox(width: 8),
                  Expanded(
                    child: Slider(
                      min: 1,
                      max: 5,
                      divisions: 4,
                      value: timeLimitMinutes.toDouble(),
                      onChanged: (val) => setState(() => timeLimitMinutes = val.toInt()),
                    ),
                  ),
                ],
              ),
            SizedBox(height: 12),
            // Game Mode (static)
            Text('Game Mode', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(child: Text('W')),
                title: Text('Word Game'),
                subtitle: Text("Find who doesn't know the secret word"),
              ),
            ),
            SizedBox(height: 16),
            // Start
            CustomButton(label: 'Start Game', onPressed: _startGame),
            SizedBox(height: 8),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showImpostersSheet,
        child: Icon(Icons.security),
        tooltip: 'Select Imposters',
      ),
    );
  }
}