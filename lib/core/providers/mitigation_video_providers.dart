import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/mitigation_video.dart';
import '../../services/mitigation_video_service.dart';

final mitigationVideoServiceProvider = Provider<MitigationVideoService>(
  (ref) => const MitigationVideoService(),
);

final mitigationVideoProvider = FutureProvider.autoDispose<MitigationVideo?>(
  (ref) => ref.watch(mitigationVideoServiceProvider).fetch(),
  retry: (_, _) => null,
);
