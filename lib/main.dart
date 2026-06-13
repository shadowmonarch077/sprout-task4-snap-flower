import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

void main() => runApp(const SnapFinderApp());

class SnapFinderApp extends StatelessWidget {
  const SnapFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snap 5 Flowers',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B4FCF)),
      ),
      home: const MissionScreen(),
    );
  }
}

// ─────────────────────────────────────────
// MISSION DATA
// ─────────────────────────────────────────
class MissionItem {
  final String name;
  final String emoji;
  bool found;
  MissionItem(this.name, this.emoji, {this.found = false});
}

// ─────────────────────────────────────────
// MISSION SCREEN — "Snap 5 Flowers Around You"
// ─────────────────────────────────────────
class MissionScreen extends StatefulWidget {
  const MissionScreen({super.key});

  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen> {
  final List<MissionItem> items = [
    MissionItem('Pink Flower', '🌸'),
    MissionItem('Yellow Flower', '🌼'),
    MissionItem('Red Flower', '🌺'),
    MissionItem('White Flower', '🤍'),
    MissionItem('Sunflower', '🌻'),
  ];

  final ImagePicker _picker = ImagePicker();
  bool _isProcessing = false;

  int get foundCount => items.where((i) => i.found).length;
  bool get allFound => foundCount == items.length;

  Future<void> _openCamera() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

    if (photo == null) return; // user cancelled

    setState(() => _isProcessing = true);

    // Simulate identification delay (in real app: send to ML model / Vision API)
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;

    final result = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _DetectionSheet(imagePath: photo.path),
    );

    setState(() => _isProcessing = false);

    if (result == true) {
      setState(() {
        final next = items.firstWhere(
              (i) => !i.found,
          orElse: () => items.first,
        );
        next.found = true;
      });

      if (allFound) {
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RewardScreen()),
            );
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Top bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFDDDDDD)),
                    ),
                    child: Row(
                      children: [
                        const Text('🌟', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 5),
                        Text(
                          '$foundCount / ${items.length}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF5B4FCF),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5B4FCF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '🌱 Sprout',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              const Text(
                'Flower Hunt! 🌷',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF222222),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Find and snap 5 flowers around you!',
                style: TextStyle(fontSize: 16, color: Color(0xFF888888)),
              ),

              const SizedBox(height: 28),

              // Mission checklist
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final item = items[i];
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 16),
                      decoration: BoxDecoration(
                        color: item.found
                            ? const Color(0xFF5B4FCF)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: item.found
                              ? const Color(0xFF5B4FCF)
                              : const Color(0xFFEAEAEA),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Text(item.emoji,
                              style: const TextStyle(fontSize: 28)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              item.name,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: item.found
                                    ? Colors.white
                                    : const Color(0xFF333333),
                              ),
                            ),
                          ),
                          Icon(
                            item.found
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: item.found
                                ? Colors.white
                                : const Color(0xFFCCCCCC),
                            size: 26,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Camera button
              if (!allFound)
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: _isProcessing ? null : _openCamera,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5B4FCF),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF5B4FCF).withOpacity(0.4),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: _isProcessing
                          ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Looking closely... 🔍',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                          : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt_rounded,
                              color: Colors.white),
                          SizedBox(width: 10),
                          Text(
                            'Open Camera & Snap!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// DETECTION RESULT BOTTOM SHEET
// ─────────────────────────────────────────
class _DetectionSheet extends StatelessWidget {
  final String imagePath;
  const _DetectionSheet({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.file(
              File(imagePath),
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 16),
          const Text('🌸', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 8),
          const Text(
            'Flower found!',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Great job spotting that! 🎉',
            style: TextStyle(fontSize: 15, color: Color(0xFF888888)),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Retake'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5B4FCF),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Add to Collection ⭐',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// REWARD SCREEN
// ─────────────────────────────────────────
class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..forward();
    _scale = Tween<double>(begin: 0.3, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF5B4FCF),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('🎉', style: TextStyle(fontSize: 36)),
                SizedBox(width: 8),
                Text('🏆', style: TextStyle(fontSize: 36)),
                SizedBox(width: 8),
                Text('🎊', style: TextStyle(fontSize: 36)),
              ],
            ),
            const SizedBox(height: 20),
            ScaleTransition(
              scale: _scale,
              child: const Text('🌻🌸🌼🌺🤍',
                  style: TextStyle(fontSize: 50)),
            ),
            const SizedBox(height: 20),
            const Text(
              'Mission Complete!',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'You found all 5 flowers! 🌟',
              style: TextStyle(fontSize: 18, color: Colors.white70),
            ),
            const SizedBox(height: 30),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '🌟 New Badge Unlocked:\n"Flower Explorer"',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: GestureDetector(
                onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    'Play Again',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF5B4FCF),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}