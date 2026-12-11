import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/magma_data.dart';
import '../../services/magma_service.dart';
import '../../services/fcm_notification_service.dart';
import 'supabase_providers.dart';

final magmaServiceProvider = Provider((ref) => const MagmaService());
final magmaVolcanoesProvider = FutureProvider<MagmaData>(
  (ref) => ref.watch(magmaServiceProvider).volcanoes(),
);
final magmaPublicationProvider = FutureProvider.family<MagmaData, String>(
  (ref, id) => ref.watch(magmaServiceProvider).publication(id),
);
final magmaReportsProvider = FutureProvider.family<MagmaData, String>(
  (ref, code) => ref.watch(magmaServiceProvider).reports(code),
);

class SelectedVolcanoNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    final user = ref.watch(currentUserProvider);
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('wero_monitoring_volcano_code');
    if (user != null && code != null) {
      try {
        await ref
            .read(supabaseClientProvider)
            ?.from('volcano_subscriptions')
            .upsert({
              'user_id': user.id,
              'volcano_code': code,
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            });
      } catch (_) {
        /* Reading cached information remains available if subscription sync fails. */
      }
    }
    return code;
  }

  Future<void> select(String code) async {
    if (!RegExp(r'^[A-Z0-9]{2,10}$').hasMatch(code)) {
      throw const FormatException('Kode tidak valid');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('wero_monitoring_volcano_code', code);
    state = AsyncData(code);
    try {
      await FcmNotificationService.instance.subscribeVolcano(code);
    } catch (_) {}
    final user = ref.read(currentUserProvider);
    if (user != null) {
      await ref
          .read(supabaseClientProvider)
          ?.from('volcano_subscriptions')
          .upsert({
            'user_id': user.id,
            'volcano_code': code,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          });
    }
  }
}

final selectedVolcanoProvider =
    AsyncNotifierProvider<SelectedVolcanoNotifier, String?>(
      SelectedVolcanoNotifier.new,
    );
