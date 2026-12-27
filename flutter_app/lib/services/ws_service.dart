import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

class MultiplayerService extends ChangeNotifier {
  String wsUrl = 'ws://10.0.2.2:8080';
  WebSocket? _socket;
  bool isConnected = false;
  String? roomId;
  String status = 'Offline (Bot Mode)';

  Future<void> connect(String playerName) async {
    try {
      status = 'Connecting...';
      notifyListeners();
      _socket =
          await WebSocket.connect(wsUrl).timeout(const Duration(seconds: 5));
      isConnected = true;
      status = 'Connected';
      notifyListeners();

      send({'type': 'join_queue', 'name': playerName});

      _socket!.listen(
        (raw) {
          final data = jsonDecode(raw as String) as Map<String, dynamic>;
          if (data['type'] == 'room_joined') {
            roomId = data['roomId'] as String?;
            status = 'Room: $roomId';
            notifyListeners();
          }
        },
        onDone: () {
          isConnected = false;
          status = 'Disconnected';
          notifyListeners();
        },
        onError: (_) {
          isConnected = false;
          status = 'Connection Error';
          notifyListeners();
        },
      );
    } catch (_) {
      isConnected = false;
      status = 'Server unreachable (Using Bots)';
      notifyListeners();
    }
  }

  void send(Map<String, dynamic> payload) {
    if (_socket != null && isConnected) {
      _socket!.add(jsonEncode(payload));
    }
  }

  void disconnect() {
    _socket?.close();
    _socket = null;
    isConnected = false;
    status = 'Offline (Bot Mode)';
    notifyListeners();
  }
}
