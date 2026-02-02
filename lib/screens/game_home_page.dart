import 'package:flutter/material.dart';
import 'pause_end_page.dart';
import 'dart:math';
import 'package:hive/hive.dart';
import 'slot_page.dart';
import 'result_page.dart';

class GameHomePage extends StatefulWidget {
  final List<Map<String, dynamic>> players;
  final int currentPlayer;
  final List<int> calories;
  final String? slotKey;
  const GameHomePage({Key? key, required this.players, required this.currentPlayer, required this.calories, this.slotKey}) : super(key: key);

  @override
  State<GameHomePage> createState() => _GameHomePageState();
}

class _GameHomePageState extends State<GameHomePage> {
  late int currentPlayer;
  late List<int> calories;
  final TextEditingController calController = TextEditingController();
  final List<String> nasibCards = [
    'Nasib: Dapat 100 kalori!',
    'Nasib: Kurang 50 kalori!',
    'Nasib: Tambah 200 kalori!',
  ];
  final List<String> peluangCards = [
    'Peluang: Dapat 1 giliran lagi!',
    'Peluang: Tukar tempat dengan pemain lain!',
    'Peluang: Hilang 100 kalori!',
  ];
  final List<String> kuizCards = [
    'Kuiz: Apakah makanan sihat?',
    'Kuiz: Berapa kalori dalam sebiji epal?',
    'Kuiz: Apakah itu BMI?',
  ];

  @override
  void initState() {
    super.initState();
    currentPlayer = widget.currentPlayer;
    calories = List<int>.from(widget.calories);
  }

  void applyCardEffect({int? calorieChange}) {
    if (calorieChange != null) {
      setState(() {
        calories[currentPlayer] += calorieChange;
      });
    }
  }

  void showStyledCardDialog({
    required String title,
    required String mainText,
    String? kcalText,
    Color? kcalColor,
    List<String>? options,
    int? correctIndex,
    String? feedback,
    int? calorieChange,
    VoidCallback? onClose,
    IconData? icon,
    Color? iconColor,
  }) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFFAFFFd9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (icon != null)
                CircleAvatar(
                  backgroundColor: iconColor?.withOpacity(0.15) ?? Colors.green[100],
                  radius: 32,
                  child: Icon(icon, color: iconColor ?? Colors.green, size: 36),
                ),
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.green)),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(mainText, style: const TextStyle(fontSize: 16)),
                    if (kcalText != null) ...[
                      const SizedBox(height: 12),
                      Text(kcalText, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kcalColor)),
                    ],
                    if (options != null && correctIndex != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(options.length, (i) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: i == correctIndex ? Colors.green : Colors.grey[300],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Text(String.fromCharCode(65 + i), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        )),
                      ),
                      const SizedBox(height: 8),
                      if (feedback != null)
                        Text(feedback, style: const TextStyle(fontSize: 12)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (calorieChange != null) applyCardEffect(calorieChange: calorieChange);
                  Navigator.pop(context);
                  if (onClose != null) onClose();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
                ),
                child: const Text('Kembali', style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.bottomRight,
                child: Icon(Icons.settings, color: Colors.green, size: 28),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void updateCalories() {
    final value = int.tryParse(calController.text);
    if (value != null) {
      setState(() {
        calories[currentPlayer] += value;
      });
      calController.clear();
    }
  }

  void nextPlayer() {
    setState(() {
      currentPlayer = (currentPlayer + 1) % widget.players.length;
    });
  }

  Future<String> saveGameSlot() async {
    final box = Hive.box('game_slots');
    final key = widget.slotKey ?? DateTime.now().toIso8601String();
    await box.put(key, {
      'players': widget.players,
      'currentPlayer': currentPlayer,
      'calories': calories,
      'timestamp': key,
      // Add more state if needed
    });
    return key;
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.players[currentPlayer];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFAFFFd9),
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.eco, color: Colors.green[700]),
            const SizedBox(width: 8),
            const Text('JejaKalori', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.green),
      ),
      backgroundColor: const Color(0xFFAFFFd9),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Giliran Pemain ${currentPlayer + 1}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.green),
                      ),
                      Text('${calories[currentPlayer]} Kalori', style: const TextStyle(fontSize: 18, color: Colors.black87)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: 0.95,
                    children: [
                      _buildCardButton(
                        context,
                        title: 'Kad Nasib',
                        icon: Icons.local_florist,
                        iconColor: Colors.orange,
                        onTap: () => showStyledCardDialog(
                          title: 'Kad Nasib',
                          mainText: 'Cuaca buruk, anda tak dapat bersenam. Tambah 150 kalori.',
                          kcalText: '+150 kcal',
                          kcalColor: Colors.red,
                          calorieChange: 150,
                          icon: Icons.local_florist,
                          iconColor: Colors.orange,
                        ),
                        color: Colors.green[200]!,
                      ),
                      _buildCardButton(
                        context,
                        title: 'Kad Peluang',
                        icon: Icons.apple,
                        iconColor: Colors.red,
                        onTap: () => showStyledCardDialog(
                          title: 'Kad Peluang',
                          mainText: 'Anda boleh menukar 150 kalori dengan pemain lain. Pilih siapa yang ingin ditukar.',
                          kcalText: '-150 kcal',
                          kcalColor: Colors.green,
                          calorieChange: -150,
                          icon: Icons.apple,
                          iconColor: Colors.red,
                        ),
                        color: Colors.green[300]!,
                      ),
                      _buildCardButton(
                        context,
                        title: 'Kad Kuiz',
                        icon: Icons.emoji_nature,
                        iconColor: Colors.green[800]!,
                        onTap: () => showStyledCardDialog(
                          title: 'Kad Kuiz',
                          mainText: 'Minuman manakah yang biasanya mempunyai paling sedikit kalori?\nA. Jus Oren\nB. Air Mineral\nC. Minuman Berkarbonat\nD. Kopi Susu',
                          options: ['Jus Oren', 'Air Mineral', 'Minuman Berkarbonat', 'Kopi Susu'],
                          correctIndex: 1,
                          feedback: 'Betul: "Bijak sekali! Air mineral adalah pilihan terbaik. Kurangkan 30 kalori."\nSalah: "Ops! Anda perlu lebih berhati-hati. Tambahkan 30 kalori."',
                          calorieChange: -30,
                          icon: Icons.emoji_nature,
                          iconColor: Colors.green[800]!,
                        ),
                        color: Colors.green[100]!,
                      ),
                      _buildCardButton(
                        context,
                        title: 'Buku Menu',
                        icon: Icons.restaurant_menu,
                        iconColor: Colors.deepPurple,
                        onTap: () {},
                        color: Colors.green[50]!,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.menu_book, color: Colors.white),
                  label: const Text('Panduan Perunding Kalori'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    controller: calController,
                    decoration: const InputDecoration(
                      labelText: 'Masukkan perubahan kalori (+200, -100, dll)',
                      border: InputBorder.none,
                      icon: Icon(Icons.local_dining, color: Colors.green),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    final value = int.tryParse(calController.text);
                    if (value != null) {
                      setState(() {
                        calories[currentPlayer] += value;
                      });
                      calController.clear();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: const Text('Update BMI (Manual)', style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      currentPlayer = (currentPlayer + 1) % widget.players.length;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: const Text('Giliran Seterusnya', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: ElevatedButton(
              onPressed: () async {
                final slotKey = await saveGameSlot();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PauseEndPage(slotKey: slotKey, onEndGame: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ResultPage(
                            players: widget.players,
                            calories: calories,
                          ),
                        ),
                        (route) => false,
                      );
                    }),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              ),
              child: const Text('Tangguh/Tamat Permainan', style: TextStyle(color: Colors.white)),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.settings, size: 32, color: Colors.green),
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardButton(BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, Colors.green[50]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.10),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: iconColor.withOpacity(0.15),
              radius: 28,
              child: Icon(icon, color: iconColor, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.green,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
} 