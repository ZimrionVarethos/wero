import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/disaster_event.dart';
import '../../models/user_profile.dart';
import '../../services/fcm_notification_service.dart';
import '../../services/notification_dismiss_service.dart';
import 'auth_providers.dart';
import 'bmkg_providers.dart';
import 'operations_providers.dart';
import 'supabase_providers.dart';

class ActiveBroadcastNotifier extends Notifier<DisasterEvent?> {
  final _dismissService = const NotificationDismissService();
  final Set<String> _dismissedIds = {};
  final Set<String> _handledAlertIds = {};
  RealtimeChannel? _realtimeChannel;
  Timer? _pollingTimer;
  bool _checking = false;
  int _generation = 0;
  bool _acceptingEvents = false;
  StreamSubscription<RemoteMessage>? _fcmSubscription;

  @override
  DisasterEvent? build() {
    final user = ref.watch(currentUserProvider);
    _generation++;
    _checking = false;
    _acceptingEvents = user != null;
    if (user == null) return null;
    final sound = ref.read(alarmSoundServiceProvider);
    ref.onDispose(() {
      _acceptingEvents = false;
      _generation++;
      unawaited(sound.stopEmergencyAlarm());
      _realtimeChannel?.unsubscribe();
      _pollingTimer?.cancel();
      _fcmSubscription?.cancel();
    });

    _listenToFcmPush();
    _initRealtimeSubscription();
    _startPeriodicPolling();
    unawaited(_loadPersistedIds());
    return null;
  }

  Future<void> _loadPersistedIds() async {
    final generation = _generation;
    final dismissed = await _dismissService.getDismissedIds();
    final handled = await _dismissService.getHandledAlertIds();
    if (generation != _generation) return;
    _dismissedIds.addAll(dismissed);
    _handledAlertIds.addAll(handled);
    await _checkRecentBroadcasts();
  }

  void _listenToFcmPush() {
    _fcmSubscription?.cancel();
    _fcmSubscription = FcmNotificationService.instance.onMessageStream.listen((
      msg,
    ) {
      _onFcmMessageReceived(msg);
    });
  }

  Future<void> _onFcmMessageReceived(RemoteMessage msg) async {
    if (!_acceptingEvents) return;
    final data = msg.data;
    if (data['kind'] == 'magma') return;
    final eventId = data['event_id'];
    if (eventId is! String || eventId.isEmpty) return;
    ref.invalidate(disasterEventsProvider);
    await _checkRecentBroadcasts();
  }

  void _initRealtimeSubscription() {
    final client = ref.read(supabaseClientProvider);
    if (client == null) return;

    try {
      _realtimeChannel = client.channel('public:disaster_events')
        ..onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'disaster_events',
          callback: (payload) {
            final record = payload.newRecord;
            if (record['is_published'] == true) {
              _onNewBroadcastReceived(DisasterEvent.fromJson(record));
            }
          },
        )
        ..subscribe();
    } catch (_) {}
  }

  void _startPeriodicPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _checkRecentBroadcasts();
    });

    _checkRecentBroadcasts();
  }

  Future<void> _checkRecentBroadcasts() async {
    if (!_acceptingEvents) return;
    final client = ref.read(supabaseClientProvider);
    if (client == null || _checking || ref.read(currentUserProvider) == null) {
      return;
    }
    final generation = _generation;
    _checking = true;
    try {
      final res = await client
          .from('disaster_events')
          .select()
          .eq('is_published', true)
          .gte(
            'occurred_at',
            DateTime.now()
                .subtract(const Duration(minutes: 15))
                .toUtc()
                .toIso8601String(),
          )
          .order('occurred_at', ascending: false)
          .limit(30);

      if (generation != _generation) return;
      for (final record in res) {
        final latest = DisasterEvent.fromJson(record);
        if (_dismissedIds.contains(latest.id)) {
          if (state?.id == latest.id) {
            state = null;
          }
          continue;
        }

        if (latest.occurredAt != null) {
          final diff = DateTime.now().difference(latest.occurredAt!).inMinutes;
          if (diff >= 0 && diff <= 15) {
            await _onNewBroadcastReceived(latest);
            if (state?.id == latest.id) break;
          }
        }
      }
    } catch (_) {
    } finally {
      if (generation == _generation) _checking = false;
    }
  }

  Future<void> _onNewBroadcastReceived(DisasterEvent event) async {
    if (!_acceptingEvents) return;
    final generation = _generation;
    final userId = ref.read(currentUserProvider)?.id;
    if (userId == null) return;
    final published = event.occurredAt;
    if (published == null) return;
    final age = DateTime.now().difference(published);
    if (age.isNegative || age > const Duration(minutes: 15)) return;
    if (_dismissedIds.contains(event.id)) return;
    if (state?.id == event.id) return;

    UserProfile? profile = ref.read(userProfileProvider).asData?.value;
    if (profile == null) {
      try {
        profile = await ref.read(userProfileProvider.future);
      } catch (_) {}
    }

    if (generation != _generation ||
        ref.read(currentUserProvider)?.id != userId) {
      return;
    }
    if (!event.isTargetedFor(profile)) {
      return;
    }
    if (state?.occurredAt != null && state!.occurredAt!.isAfter(published)) {
      return;
    }

    state = event;

    ref.invalidate(disasterEventsProvider);

    final alreadyAlerted = _handledAlertIds.contains(event.id);
    _handledAlertIds.add(event.id);
    unawaited(_dismissService.markAlertHandled(event.id));

    final sev = event.severity.toUpperCase();
    if (!alreadyAlerted &&
        (sev == 'AWAS' || sev == 'SIAGA' || sev == 'CRITICAL')) {
      ref.read(alarmSoundServiceProvider).startEmergencyAlarm();
    }
  }

  void dismiss() {
    if (state != null) {
      final id = state!.id;
      _dismissedIds.add(id);
      unawaited(_dismissService.dismiss(id));
    }
    state = null;
    ref.read(alarmSoundServiceProvider).stopEmergencyAlarm();
  }

  void dismissById(String id) {
    _dismissedIds.add(id);
    unawaited(_dismissService.dismiss(id));
    if (state?.id == id) {
      state = null;
      ref.read(alarmSoundServiceProvider).stopEmergencyAlarm();
    }
  }
}

final activeBroadcastAlertProvider =
    NotifierProvider<ActiveBroadcastNotifier, DisasterEvent?>(
      ActiveBroadcastNotifier.new,
    );
