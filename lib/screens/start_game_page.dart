import 'package:flutter/material.dart';
import 'game_home_page.dart';
import 'dart:math';

class StartGamePage extends StatefulWidget {
  final List<Map<String, dynamic>> players;
  const StartGamePage({Key? key, required this.players}) : super(key: key);

  @override
  State<StartGamePage> createState() => _StartGamePageState();
}

class _StartGamePageState extends State<StartGamePage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.15).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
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
          ..._buildConfetti(),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.eco, color: Colors.green[800], size: 40),
                    const SizedBox(width: 8),
                    const Text(
                      'JejaKalori',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2,
                        shadows: [Shadow(color: Colors.green, blurRadius: 8)],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                ScaleTransition(
                  scale: _pulseAnim,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GameHomePage(players: widget.players, currentPlayer: 0, calories: List.generate(widget.players.length, (_) => 0)),
                        ),
                      );
                    },
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF56ab2f), Color(0xFFa8e063)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.4),
                            blurRadius: 24,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(Icons.play_arrow, size: 64, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'MULAKAN PERMAINAN',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.white,
                    shadows: [Shadow(color: Colors.green, blurRadius: 8)],
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  label: const Text('Kembali', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                    elevation: 8,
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

  List<Widget> _buildConfetti() {
    final random = Random();
    return List.generate(18, (i) {
      final left = random.nextDouble() * MediaQuery.of(context).size.width;
      final top = random.nextDouble() * 180;
      final color = [Colors.green, Colors.yellow, Colors.orange, Colors.lightGreen, Colors.white][random.nextInt(5)];
      return Positioned(
        left: left,
        top: top,
        child: Icon(Icons.circle, color: color.withOpacity(0.18 + random.nextDouble() * 0.3), size: 10.0 + random.nextDouble() * 16),
      );
    });
  }
} 