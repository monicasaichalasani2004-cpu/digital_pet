// Name: Monica Sai

import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const DigitalPetApp());
}

class DigitalPetApp extends StatelessWidget {
  const DigitalPetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Digital Pet',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const PetHomePage(),
    );
  }
}

class PetHomePage extends StatefulWidget {
  const PetHomePage({super.key});

  @override
  State<PetHomePage> createState() => _PetHomePageState();
}

class _PetHomePageState extends State<PetHomePage> {
  int hungerLevel = 50;
  int happinessLevel = 50;
  int energyLevel = 100;

  String petName = "";
  final TextEditingController _nameController = TextEditingController();

  String _selectedActivity = "Play";

  Timer? _hungerTimer;
  DateTime? _happyStart;

  @override
  void initState() {
    super.initState();
    // Hunger increases every 30s
    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      setState(() {
        hungerLevel = (hungerLevel + 5).clamp(0, 100);
        happinessLevel = (happinessLevel - 2).clamp(0, 100);
      });
      _checkWinLoss();
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    super.dispose();
  }

  // ---------------- UI Helpers ----------------
  Color getPetColor() {
    if (happinessLevel > 70) return Colors.green;
    if (happinessLevel >= 30) return Colors.yellow;
    return Colors.red;
  }

  String getMoodText() {
    if (happinessLevel > 70) return "Happy 🙂";
    if (happinessLevel >= 30) return "Neutral 😐";
    return "Unhappy 😢";
  }

  // ---------------- Actions ----------------
  void _feedPet() {
    setState(() {
      hungerLevel = (hungerLevel - 20).clamp(0, 100);
      happinessLevel = (happinessLevel + 5).clamp(0, 100);
    });
    _checkWinLoss();
  }

  void _playPet() {
    setState(() {
      happinessLevel = (happinessLevel + 10).clamp(0, 100);
      energyLevel = (energyLevel - 15).clamp(0, 100);
    });
    _checkWinLoss();
  }

  void _sleepPet() {
    setState(() {
      energyLevel = (energyLevel + 25).clamp(0, 100);
      hungerLevel = (hungerLevel + 5).clamp(0, 100);
    });
    _checkWinLoss();
  }

  void _performActivity() {
    if (_selectedActivity == "Play") {
      _playPet();
    } else if (_selectedActivity == "Sleep") {
      _sleepPet();
    } else if (_selectedActivity == "Walk") {
      setState(() {
        happinessLevel = (happinessLevel + 7).clamp(0, 100);
        hungerLevel = (hungerLevel + 5).clamp(0, 100);
        energyLevel = (energyLevel - 10).clamp(0, 100);
      });
      _checkWinLoss();
    }
  }

  // ---------------- Win/Loss Logic ----------------
  void _checkWinLoss() {
    if (happinessLevel > 80) {
      _happyStart ??= DateTime.now();
      if (DateTime.now().difference(_happyStart!).inMinutes >= 3) {
        _showDialog("You Win!", "Your pet has been happy for 3 minutes! 🎉");
      }
    } else {
      _happyStart = null;
    }

    if (hungerLevel >= 100 && happinessLevel <= 10) {
      _showDialog("Game Over", "Your pet is too hungry and unhappy 💔");
    }
  }

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Digital Pet")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Pet Name input
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Enter Pet Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  petName = _nameController.text.trim();
                });
              },
              child: const Text("Set Pet Name"),
            ),

            const SizedBox(height: 16),

            // Pet Display
            Text(
              petName.isEmpty ? "Your Pet" : petName,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Image.asset(
              "assets/pet.png",
              color: getPetColor(),
              colorBlendMode: BlendMode.modulate,
              width: 150,
              height: 150,
            ),
            Text(
              getMoodText(),
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 16),

            // Bars
            Text("Hunger: $hungerLevel"),
            LinearProgressIndicator(value: hungerLevel / 100),
            const SizedBox(height: 8),
            Text("Happiness: $happinessLevel"),
            LinearProgressIndicator(value: happinessLevel / 100),
            const SizedBox(height: 8),
            Text("Energy: $energyLevel"),
            LinearProgressIndicator(value: energyLevel / 100),

            const SizedBox(height: 20),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(onPressed: _feedPet, child: const Text("Feed")),
                ElevatedButton(onPressed: _playPet, child: const Text("Play")),
                ElevatedButton(onPressed: _sleepPet, child: const Text("Sleep")),
              ],
            ),

            const SizedBox(height: 20),

            // Activity selection
            DropdownButton<String>(
              value: _selectedActivity,
              items: const [
                DropdownMenuItem(value: "Play", child: Text("Play")),
                DropdownMenuItem(value: "Sleep", child: Text("Sleep")),
                DropdownMenuItem(value: "Walk", child: Text("Walk")),
              ],
              onChanged: (val) {
                setState(() {
                  _selectedActivity = val!;
                });
              },
            ),
            ElevatedButton(
              onPressed: _performActivity,
              child: const Text("Do Activity"),
            ),
          ],
        ),
      ),
    );
  }
}