import 'package:flutter/material.dart';
import '../models/player.dart';

class VotingScreen extends StatelessWidget {
  final List<Player> players;
  const VotingScreen({super.key, required this.players});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Vote Imposter")),
      body: ListView.builder(
        itemCount: players.length,
        itemBuilder: (context, index) {
          final p = players[index];
          return ListTile(
            title: Text(p.name),
            trailing: Icon(Icons.how_to_vote),
            onTap: () {
              // voting logic placeholder
            },
          );
        },
      ),
    );
  }
}
