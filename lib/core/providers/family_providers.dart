import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/emergency_contact.dart';
import '../../models/family_checkin.dart';
import '../../models/family_snapshot.dart';
import '../../services/family_service.dart';
import 'supabase_providers.dart';

final familyLinkLauncherProvider = Provider<Future<bool> Function(Uri)>((ref) {
  return (uri) => launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
    webOnlyWindowName: '_blank',
  );
});

final familyServiceProvider = Provider<FamilyService>((ref) {
  ref.watch(currentUserProvider);
  final client = ref.watch(supabaseClientProvider);
  return FamilyService(client);
});

final emergencyContactsProvider =
    FutureProvider.autoDispose<FamilySnapshot<EmergencyContact>>((ref) async {
      final service = ref.watch(familyServiceProvider);
      final user = ref.watch(currentUserProvider);
      final userId = user?.id ?? 'guest_user';
      return service.loadContacts(userId);
    });

final familyCheckinsProvider =
    FutureProvider.autoDispose<FamilySnapshot<FamilyCheckin>>((ref) async {
      final service = ref.watch(familyServiceProvider);
      return service.loadCheckins();
    });
