import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class AlarmSoundService {
  factory AlarmSoundService() => _instance;

  AlarmSoundService._internal() : _player = AudioPlayer();

  static final AlarmSoundService _instance = AlarmSoundService._internal();

  static const MethodChannel _vibrationChannel = MethodChannel(
    'com.siagaku.wero/vibration',
  );

  final AudioPlayer _player;
  Timer? _hapticTimer;
  bool _isPlaying = false;
  int _playSessionId = 0;

  bool get isPlaying => _isPlaying;

  static const String emergencySirenUrl =
      'https://assets.mixkit.co/active_storage/sfx/2869/2869-preview.mp3';

  Future<void> startEmergencyAlarm({String? audioUrl}) async {
    if (_isPlaying) return;
    _isPlaying = true;
    final session = ++_playSessionId;

    try {
      await _vibrationChannel.invokeMethod('vibrateEmergency');
    } catch (_) {}

    if (!_isPlaying || _playSessionId != session) return;
    _triggerHaptic();
    _hapticTimer?.cancel();
    _hapticTimer = Timer.periodic(const Duration(milliseconds: 600), (_) {
      if (_isPlaying && _playSessionId == session) {
        _triggerHaptic();
      }
    });

    try {
      await _player.setReleaseMode(ReleaseMode.loop);

      if (!_isPlaying || _playSessionId != session) {
        await _player.setReleaseMode(ReleaseMode.release);
        await _player.pause();
        await _player.stop();
        return;
      }

      await _player.play(UrlSource(audioUrl ?? emergencySirenUrl), volume: 1.0);

      if (!_isPlaying || _playSessionId != session) {
        await _player.setReleaseMode(ReleaseMode.release);
        await _player.pause();
        await _player.stop();
      }
    } catch (_) {}
  }

  void _triggerHaptic() {
    try {
      unawaited(HapticFeedback.heavyImpact().catchError((_) {}));
    } catch (_) {}
  }

  Future<void> stopEmergencyAlarm() async {
    _isPlaying = false;
    _playSessionId++;
    _hapticTimer?.cancel();
    _hapticTimer = null;
    try {
      await _vibrationChannel.invokeMethod('stopVibration');
    } catch (_) {}
    try {
      await _player.setReleaseMode(ReleaseMode.release);
      await _player.pause();
      await _player.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await stopEmergencyAlarm();
    await _player.dispose();
  }
}
