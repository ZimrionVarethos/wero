import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../../services/web_demo_login_service.dart';

final hostedWebDemoProvider = Provider<bool>(
  (ref) => AppConfig.isHostedWebDemo,
);

final webDemoCredentialsProvider =
    FutureProvider.autoDispose<WebDemoCredentials?>(
      (ref) => const WebDemoLoginService().fetch(
        enabled: ref.watch(hostedWebDemoProvider),
        backendUrl: AppConfig.webBackendUrl,
      ),
    );
