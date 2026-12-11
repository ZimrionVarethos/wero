import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/region.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/fcm_notification_service.dart';
import 'supabase_providers.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthService(client);
});

final regionsListProvider = FutureProvider<List<Region>>((ref) async {
  final service = ref.watch(authServiceProvider);
  return service.fetchRegions();
});

class UserProfileNotifier extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    final service = ref.watch(authServiceProvider);

    ref.watch(authStateChangesProvider);
    final profile = await service.fetchProfile();
    if (profile?.regionName != null) {
      unawaited(
        FcmNotificationService.instance.syncRegionTopic(profile!.regionName),
      );
    }
    return profile;
  }

  Future<void> updateProfile({String? displayName, String? regionId}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final service = ref.read(authServiceProvider);
      final updated = await service.updateProfile(
        displayName: displayName,
        regionId: regionId,
      );
      if (updated.regionName != null) {
        unawaited(
          FcmNotificationService.instance.syncRegionTopic(updated.regionName),
        );
      }
      return updated;
    });
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

final userProfileProvider =
    AsyncNotifierProvider<UserProfileNotifier, UserProfile?>(
      UserProfileNotifier.new,
    );
