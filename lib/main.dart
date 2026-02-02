import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:math';
import 'screens/slot_page.dart';
import 'package:audioplayers/audioplayers.dart';
import '../music_controller.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('game_slots');
  runApp(const MaterialApp(
    home: WelcomeScreen(),
    debugShowCheckedModeBanner: false,
  ));
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnim;
  late AnimationController _bgController;
  final _musicController = MusicController();

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.15)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _bgController =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat(reverse: true);

    // Initialize music after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // For web, we need to wait for user interaction
      if (kIsWeb) {
        debugPrint(
            'Web platform detected, waiting for user interaction to play audio');
      } else {
        await _musicController.play();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _bgController.dispose();
    _musicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBuilder(
        animation: _bgController,
        builder: (context, child) {
          final t = _bgController.value;
          return Stack(
            children: [
              // Animated shifting green gradient background
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.lerp(
                          const Color(0xFFa8e063), const Color(0xFF56ab2f), t)!,
                      Color.lerp(
                          const Color(0xFF56ab2f), const Color(0xFFa8e063), t)!,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              // Animated floating fruit/leaf icons
              ..._buildAnimatedFloatingIcons(t),
              // Main content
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
                            shadows: [
                              Shadow(color: Colors.green, blurRadius: 8)
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    ScaleTransition(
                      scale: _pulseAnim,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const SlotPage()),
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
                            child: Icon(Icons.play_arrow,
                                size: 64, color: Colors.white),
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
                  ],
                ),
              ),
              // Floating settings button
              Positioned(
                bottom: 32,
                right: 32,
                child: FloatingActionButton(
                  backgroundColor: Colors.green[700],
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const SettingsPage()),
                    );
                  },
                  child: const Icon(Icons.settings, color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildAnimatedFloatingIcons(double t) {
    final icons = <IconData>[
      Icons.apple,
      Icons.eco,
      Icons.local_florist,
      Icons.emoji_nature,
      Icons.restaurant_menu,
      Icons.spa,
      Icons.grass,
    ];
    final colors = <Color>[
      Colors.redAccent,
      Colors.greenAccent,
      Colors.orangeAccent,
      Colors.lightGreen,
      Colors.deepPurpleAccent,
      Colors.yellowAccent,
      Colors.tealAccent,
    ];
    final random = Random(42); // fixed seed for consistent layout
    return List.generate(8, (i) {
      final icon = icons[random.nextInt(icons.length)];
      final color = colors[random.nextInt(colors.length)];
      final baseTop = 80.0 + i * 60;
      final baseLeft = 40.0 + (i % 4) * 70;
      final floatY = 20 * sin(t * 2 * pi + i);
      final floatX = 10 * cos(t * 2 * pi + i);
      return Positioned(
        top: baseTop + floatY,
        left: baseLeft + floatX,
        child: Opacity(
          opacity: 0.18,
          child: Icon(icon, color: color, size: 54 + (i % 3) * 12.0),
        ),
      );
    });
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool isMusicOn = MusicController().isPlaying;
  final _musicController = MusicController();

  void _toggleMusic() async {
    await _musicController.toggle();
    setState(() {
      isMusicOn = _musicController.isPlaying;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFAFFFd9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
                child: Image.asset(
                  'assets/images/jejakalori_logo.png',
                  height: 60,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'TETAPAN',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _toggleMusic,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isMusicOn
                            ? Colors.green.withOpacity(0.2)
                            : Colors.grey.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isMusicOn ? Icons.volume_up : Icons.volume_off,
                        color: isMusicOn ? Colors.green[800] : Colors.grey[800],
                        size: 48,
                      ),
                    ),
                  ),
                  const SizedBox(width: 32),
                  IconButton(
                    iconSize: 48,
                    icon: const Icon(Icons.info, color: Colors.black),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Info'),
                          content: const Text(
                              'Ini adalah aplikasi JejaKalori versi demo.\n\nUntuk pertanyaan lanjut, hubungi pembangun.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Tutup'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            bottom: 32,
            right: 32,
            child: Icon(Icons.settings, color: Colors.green, size: 40),
          ),
        ],
      ),
    );
  }
}
