import 'dart:async';
import 'package:flutter/material.dart';

class TimerService extends ChangeNotifier {
  static final TimerService _instance = TimerService._internal();
  factory TimerService() => _instance;
  TimerService._internal();

  Duration _connectionTime = Duration.zero;
  StreamSubscription? _timerSubscription;
  bool _isConnected = false;

  Duration get connectionTime => _connectionTime;
  bool get isConnected => _isConnected;

  void startTimer() {
    if (_timerSubscription != null) return; // Already running
    
    _isConnected = true;
    _timerSubscription = Stream.periodic(const Duration(seconds: 1)).listen((_) {
      _connectionTime = Duration(seconds: _connectionTime.inSeconds + 1);
      notifyListeners();
    });
    notifyListeners();
  }

  void stopTimer() {
    _timerSubscription?.cancel();
    _timerSubscription = null;
    _isConnected = false;
    _connectionTime = Duration.zero;
    notifyListeners();
  }

  void pauseTimer() {
    _timerSubscription?.cancel();
    _timerSubscription = null;
    _isConnected = false;
    notifyListeners();
  }

  void resumeTimer() {
    if (_connectionTime.inSeconds > 0) {
      startTimer();
    }
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  void dispose() {
    _timerSubscription?.cancel();
    super.dispose();
  }
}
