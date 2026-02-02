import 'package:flutter/material.dart';
import '../main.dart';
import 'dart:math';

class ResultPage extends StatelessWidget {
  final List<Map<String, dynamic>> players;
  final List<int> calories;
  const ResultPage({Key? key, required this.players, required this.calories}) : super(key: key);

  double calculateBMI(double weight, double heightCm) {
    if (weight <= 0 || heightCm <= 0) return 0.0;
    final heightM = heightCm / 100.0;
    if (heightM == 0) return 0.0;
    return weight / (heightM * heightM);
  }

  @override
  Widget build(BuildContext context) {
    final playerResults = List.generate(players.length, (i) {
      final p = players[i];
      final double beratAwal = double.tryParse(p['berat'].toString()) ?? 0.0;
      final double tinggi = double.tryParse(p['tinggi'].toString()) ?? 0.0;
      final double bmiAwal = (p['bmiAwal'] is double)
          ? p['bmiAwal']
          : double.tryParse(p['bmiAwal'].toString()) ?? 0.0;
      final double beratAkhir = beratAwal + (calories[i] / 7700.0);
      final double bmiAkhir = calculateBMI(beratAkhir, tinggi);
      return {
        ...p,
        'bmiAwal': bmiAwal,
        'bmiAkhir': bmiAkhir,
        'beratAkhir': beratAkhir,
        'playerNum': i + 1,
      };
    });
    playerResults.sort((a, b) => (a['bmiAkhir'] - 22).abs().compareTo((b['bmiAkhir'] - 22).abs()));
    final medalIcons = [Icons.emoji_events, Icons.military_tech, Icons.emoji_events_outlined];
    final medalColors = [Colors.amber, Colors.grey, Colors.brown[400]];
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.eco, color: Colors.green[700]),
            const SizedBox(width: 8),
            const Text('KEPUTUSAN', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.green),
      ),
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
          ..._buildConfetti(context),
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...playerResults.asMap().entries.map((entry) {
                    final idx = entry.key + 1;
                    final p = entry.value;
                    final isTop3 = entry.key < 3;
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 8,
                      color: Colors.green[100],
                      child: Padding(
                        padding: const EdgeInsets.all(18.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isTop3)
                              Padding(
                                padding: const EdgeInsets.only(right: 12.0, top: 8),
                                child: Icon(medalIcons[entry.key], color: medalColors[entry.key], size: 36),
                              ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('#$idx', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                                  Text('Nama: ${p['nama']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text('Jantina: ${p['jantina']}'),
                                  Text('Berat: ${p['berat']}kg'),
                                  Text('Tinggi: ${p['tinggi']}cm'),
                                  Text('Tahap Aktiviti: ${p['aktiviti']}'),
                                  const SizedBox(height: 8),
                                  Text('BMI Awal: ${p['bmiAwal'] > 0 ? p['bmiAwal'].toStringAsFixed(1) : '-'}'),
                                  Text('BMI Akhir: ${p['bmiAkhir'] > 0 ? p['bmiAkhir'].toStringAsFixed(1) : '-'}'),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                Text('PEMAIN ${p['playerNum']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                const CircleAvatar(radius: 24, backgroundColor: Colors.black12, child: Icon(Icons.person, size: 32)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Image.network(
                      'https://www.cdc.gov/healthyweight/images/assessing/bmi-adult-fb-600x315.jpg',
                      height: 100,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Text('BMI Chart'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                          (route) => false,
                        );
                      },
                      icon: const Icon(Icons.home, color: Colors.white),
                      label: const Text('Halaman Utama', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                        elevation: 8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Icon(Icons.settings, color: Colors.green, size: 32),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildConfetti(BuildContext context) {
    final random = Random();
    return List.generate(24, (i) {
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