import 'package:flutter/material.dart';
import 'player_count_page.dart';
import 'package:hive/hive.dart';
import 'game_home_page.dart';

class SlotPage extends StatefulWidget {
  const SlotPage({Key? key}) : super(key: key);

  @override
  State<SlotPage> createState() => _SlotPageState();
}

class _SlotPageState extends State<SlotPage> {
  bool showSlots = false;
  final List<Map<String, String>> dummySlots = [
    {'name': 'ADAM FARID KEMANG', 'date': '17/1/97 - 10:43AM'},
    {'name': 'ADAM FARID', 'date': '18/12/24 - 14:20PM'},
  ];

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('game_slots');
    final slots = box.toMap();
    final slotIcons = [Icons.apple, Icons.eco, Icons.local_florist, Icons.emoji_nature, Icons.restaurant_menu, Icons.spa, Icons.grass];
    final slotColors = [Colors.green[200], Colors.green[300], Colors.green[100], Colors.green[50], Colors.green[400]];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFAFFFd9),
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.eco, color: Colors.green[700]),
            const SizedBox(width: 8),
            const Text('Slot Permainan', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.green),
      ),
      backgroundColor: const Color(0xFFAFFFd9),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFa8e063), Color(0xFF56ab2f)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24),
            child: Column(
              children: [
                const SizedBox(height: 10),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: !showSlots
                      ? Column(
                          key: const ValueKey('main'),
                          children: [
                            _buildVibrantButton(
                              context,
                              icon: Icons.add_circle_outline,
                              label: 'Permainan Baru',
                              color: Colors.green[700]!,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const PlayerCountPage()),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildVibrantButton(
                              context,
                              icon: Icons.save,
                              label: 'Slot Permainan',
                              color: Colors.green[400]!,
                              onTap: () {
                                setState(() {
                                  showSlots = true;
                                });
                              },
                            ),
                          ],
                        )
                      : Column(
                          key: const ValueKey('slots'),
                          children: [
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green[100],
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withOpacity(0.08),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text('Slot Permainan', style: TextStyle(color: Colors.green, fontSize: 18, fontWeight: FontWeight.bold)),
                              ),
                            ),
                            ...slots.entries.map((entry) {
                              final key = entry.key;
                              final slot = entry.value;
                              final loadedPlayers = (slot['players'] as List)
                                  .map((p) => Map<String, dynamic>.from(p as Map))
                                  .toList();
                              final loadedCalories = (slot['calories'] as List).map((c) => c as int).toList();
                              final loadedCurrentPlayer = slot['currentPlayer'] as int? ?? 0;
                              final slotIcon = slotIcons[key.hashCode % slotIcons.length];
                              final slotColor = slotColors[key.hashCode % slotColors.length]!;
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                elevation: 6,
                                color: slotColor,
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.white,
                                    child: Icon(slotIcon, color: Colors.green[700]),
                                  ),
                                  title: Text('Slot: ${slot['timestamp']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                                  subtitle: Text('Pemain: ${loadedPlayers.map((p) => p['nama']).join(", ")}'),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => GameHomePage(
                                          players: loadedPlayers,
                                          currentPlayer: loadedCurrentPlayer,
                                          calories: loadedCalories,
                                          slotKey: key,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            }).toList(),
                            const SizedBox(height: 16),
                            _buildVibrantButton(
                              context,
                              icon: Icons.arrow_back,
                              label: 'Kembali',
                              color: Colors.green[700]!,
                              onTap: () {
                                setState(() {
                                  showSlots = false;
                                });
                              },
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 32,
            right: 32,
            child: FloatingActionButton(
              backgroundColor: Colors.green[700],
              onPressed: () {},
              child: const Icon(Icons.settings, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVibrantButton(BuildContext context, {required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, Colors.green[100]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 