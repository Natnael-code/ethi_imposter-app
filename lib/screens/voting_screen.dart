import 'package:flutter/material.dart';
import '../models/player.dart';

class VotingScreen extends StatefulWidget {
  final List<Player> players;
  const VotingScreen({super.key, required this.players});

  @override
  _VotingScreenState createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  Player? selectedPlayer;
  bool revealed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(title: const Text("The Trial"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "Who is the Imposter?",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                "Select the player the group voted for.",
                style: TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: widget.players.length,
                itemBuilder: (ctx, i) {
                  final p = widget.players[i];
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: selectedPlayer == p
                          ? Colors.blue[100]
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selectedPlayer == p
                            ? Colors.blue
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: ListTile(
                      title: Text(
                        p.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue[800],
                        child: Text(
                          p.name[0].toUpperCase(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      trailing: revealed && p.isImposter
                          ? const Icon(
                              Icons.security,
                              color: Colors.red,
                              size: 30,
                            )
                          : null,
                      onTap: revealed
                          ? null
                          : () => setState(() => selectedPlayer = p),
                    ),
                  );
                },
              ),
            ),
            if (selectedPlayer != null && !revealed)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: ElevatedButton(
                  onPressed: () => setState(() => revealed = true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    minimumSize: const Size(double.infinity, 60),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    "REVEAL ${selectedPlayer!.name.toUpperCase()}'S IDENTITY",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            if (revealed) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: selectedPlayer!.isImposter
                      ? Colors.green[50]
                      : Colors.red[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: selectedPlayer!.isImposter
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      selectedPlayer!.isImposter
                          ? Icons.check_circle
                          : Icons.cancel,
                      color: selectedPlayer!.isImposter
                          ? Colors.green
                          : Colors.red,
                      size: 50,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      selectedPlayer!.isImposter
                          ? "WELL DONE!\nYou caught the Imposter!"
                          : "WRONG CHOICE!\n${selectedPlayer!.name} was Innocent!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: selectedPlayer!.isImposter
                            ? Colors.green[800]
                            : Colors.red[800],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).popUntil((route) => route.isFirst),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text("NEW PLAYERS"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).pop(), // Goes back to Category Settings
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text(
                        "PLAY AGAIN",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
