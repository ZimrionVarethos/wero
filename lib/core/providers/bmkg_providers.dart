import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/bmkg_quake.dart';
import '../../services/alarm_sound_service.dart';
import '../../services/bmkg_alert_service.dart';

final alarmSoundServiceProvider = Provider<AlarmSoundService>((ref) {
  final service = AlarmSoundService();
  ref.onDispose(() => service.dispose());
  return service;
});

final bmkgAlertServiceProvider = Provider<BmkgAlertService>((ref) {
  return const BmkgAlertService();
});

final latestBmkgQuakeProvider = FutureProvider.autoDispose<BmkgQuake>((
  ref,
) async {
  return ref.watch(bmkgAlertServiceProvider).fetchLatestQuake();
});

final recentBmkgQuakesProvider = FutureProvider.autoDispose<List<BmkgQuake>>((
  ref,
) async {
  return ref.watch(bmkgAlertServiceProvider).fetchRecentQuakes();
});
