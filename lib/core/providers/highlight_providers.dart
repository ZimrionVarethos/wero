import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/bmkg_quake.dart';
import 'bmkg_providers.dart';

final highlightQuakeProvider = FutureProvider.autoDispose<BmkgQuake>(
  (ref) => ref.watch(bmkgAlertServiceProvider).fetchLatestQuake(),
  retry: (_, _) => null,
);
