import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/ws_service.dart';
import 'game_screen.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  final MultiplayerService _ws = MultiplayerService();
  String _selectedOrientation = 'Auto';

  void _applyOrientation(String mode) {
    setState(() => _selectedOrientation = mode);
    if (mode == 'Portrait') {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } else if (mode == 'Landscape') {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  void _openTable() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [
              Color(0xFF145C42),
              Color(0xFF0A2E20),
              Color(0xFF051610),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF0D3828),
                        border: Border.all(
                            color: const Color(0xFFD4AF37), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFFD4AF37).withValues(alpha: 0.28),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: const Text(
                        '♠',
                        style:
                            TextStyle(fontSize: 44, color: Color(0xFFFFD54F)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'CALL BREAK',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '5-Round Classic Spades Trump  •  Portrait & Landscape',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFB8D4C8), fontSize: 13),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: _openTable,
                        icon: const Icon(Icons.play_arrow_rounded, size: 28),
                        label: const Text(
                          'PLAY QUICK MATCH (AI BOTS)',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFFFE082),
                          side: const BorderSide(color: Color(0xFFD4AF37)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () async {
                          await _ws.connect('Player');
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('Multiplayer: ${_ws.status}')),
                            );
                          }
                        },
                        icon: const Icon(Icons.public_rounded),
                        label: const Text(
                          'CONNECT ONLINE LOBBY',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'GAMEPLAY ORIENTATION',
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 11,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'Auto', label: Text('Auto')),
                        ButtonSegment(
                            value: 'Portrait', label: Text('Vertical')),
                        ButtonSegment(
                            value: 'Landscape', label: Text('Horizontal')),
                      ],
                      selected: {_selectedOrientation},
                      onSelectionChanged: (set) => _applyOrientation(set.first),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
