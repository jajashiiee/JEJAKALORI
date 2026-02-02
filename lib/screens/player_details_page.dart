import 'package:flutter/material.dart';
import 'start_game_page.dart';

double calculateBMI(double weight, double heightCm) {
  if (weight <= 0 || heightCm <= 0) return 0.0;
  final heightM = heightCm / 100.0;
  if (heightM == 0) return 0.0;
  return weight / (heightM * heightM);
}

class PlayerDetailsPage extends StatefulWidget {
  final int playerCount;
  const PlayerDetailsPage({super.key, required this.playerCount});

  @override
  State<PlayerDetailsPage> createState() => _PlayerDetailsPageState();
}

class _PlayerDetailsPageState extends State<PlayerDetailsPage> {
  int currentPlayer = 1;
  final List<Map<String, dynamic>> players = [];
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  String gender = 'Lelaki';
  String activity = 'Rendah';
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();

  void nextPlayer() {
    if (_formKey.currentState!.validate()) {
      final double berat = double.tryParse(weightController.text) ?? 0.0;
      final double tinggi = double.tryParse(heightController.text) ?? 0.0;
      final double bmiAwal = calculateBMI(berat, tinggi);
      players.add({
        'nama': nameController.text,
        'jantina': gender,
        'berat': weightController.text,
        'tinggi': heightController.text,
        'aktiviti': activity,
        'bmiAwal': bmiAwal,
      });
      if (currentPlayer < widget.playerCount) {
        setState(() {
          currentPlayer++;
          nameController.clear();
          weightController.clear();
          heightController.clear();
          gender = 'Lelaki';
          activity = 'Rendah';
        });
      } else {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Selesai'),
            content: const Text('Semua maklumat pemain telah diisi!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => StartGamePage(players: players),
                    ),
                  );
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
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
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.emoji_people, color: Colors.green[800], size: 36),
                        const SizedBox(width: 8),
                        Text('Maklumat Pemain $currentPlayer', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(color: Colors.green, blurRadius: 8)])),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _buildStepper(),
                    const SizedBox(height: 18),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          _buildField(
                            icon: Icons.person,
                            label: 'Nama',
                            controller: nameController,
                            validator: (value) => value == null || value.isEmpty ? 'Sila masukkan nama' : null,
                          ),
                          const SizedBox(height: 12),
                          _buildDropdownField(
                            icon: Icons.wc,
                            label: 'Jantina',
                            value: gender,
                            items: const ['Lelaki', 'Perempuan'],
                            onChanged: (val) => setState(() => gender = val!),
                          ),
                          const SizedBox(height: 12),
                          _buildField(
                            icon: Icons.monitor_weight,
                            label: 'Berat (kg)',
                            controller: weightController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              final v = double.tryParse(value ?? '');
                              if (v == null || v <= 0) return 'Masukkan berat yang sah';
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildField(
                            icon: Icons.height,
                            label: 'Tinggi (cm)',
                            controller: heightController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              final v = double.tryParse(value ?? '');
                              if (v == null || v <= 0) return 'Masukkan tinggi yang sah';
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildDropdownField(
                            icon: Icons.directions_run,
                            label: 'Tahap Aktiviti',
                            value: activity,
                            items: const ['Rendah', 'Tinggi'],
                            onChanged: (val) => setState(() => activity = val!),
                          ),
                          const SizedBox(height: 30),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[700],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                              elevation: 8,
                            ),
                            onPressed: nextPlayer,
                            icon: Icon(currentPlayer < widget.playerCount ? Icons.arrow_forward : Icons.check, color: Colors.white),
                            label: Text(
                              currentPlayer < widget.playerCount ? 'Seterusnya (Pemain ${currentPlayer + 1})' : 'Selesai',
                              style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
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

  Widget _buildStepper() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.playerCount, (i) {
        final isActive = i < currentPlayer;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 24,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? Colors.green[700] : Colors.green[200],
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }

  Widget _buildField({required IconData icon, required String label, required TextEditingController controller, TextInputType? keyboardType, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.green[700]),
        labelText: label,
        labelStyle: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        filled: true,
        fillColor: Colors.green[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: Colors.green)),
      ),
    );
  }

  Widget _buildDropdownField({required IconData icon, required String label, required String value, required List<String> items, required ValueChanged<String?> onChanged}) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.green[700]),
        labelText: label,
        labelStyle: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        filled: true,
        fillColor: Colors.green[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: Colors.green)),
      ),
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
    );
  }
} 