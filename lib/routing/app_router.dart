import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/supabase_providers.dart';
import 'app_routes.dart';
import 'auth_redirect.dart';

import '../data/geology_guides_data.dart';
import '../models/community_post.dart';
import '../models/emergency_guide.dart';
import '../screens/activity_screen.dart';
import '../screens/magma/magma_screen.dart';
import '../screens/magma/magma_notifications_screen.dart';
import '../screens/assistant/assistant_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/community/community_feed_screen.dart';
import '../screens/community/create_post_screen.dart';
import '../screens/community/post_detail_screen.dart';
import '../screens/explore_screen.dart';
import '../screens/family/family_screen.dart';
import '../screens/guides/emergency_guide_detail_screen.dart';
import '../screens/guides/emergency_guides_screen.dart';
import '../screens/moderation/moderation_screen.dart';
import '../screens/onboarding_region_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/operations/bmkg_quakes_screen.dart';
import '../screens/operations/evacuation_screen.dart';
import '../screens/operations/volunteer_tasks_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/statistics_screen.dart';
import '../screens/system/app_state_screen.dart';
import '../screens/learning/mitigation_video_screen.dart';

export 'app_routes.dart';

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen(currentUserProvider, (_, _) => notifyListeners());
  }
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  final notifier = RouterNotifier(ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  final router = GoRouter(
    refreshListenable: notifier,
    initialLocation: ref.read(currentUserProvider) != null
        ? AppRoutes.activity
        : AppRoutes.onboarding,
    debugLogDiagnostics: false,
    redirect: (context, state) => authenticationRedirect(
      isAuthenticated: ref.read(currentUserProvider) != null,
      location: state.uri,
    ),
    routes: [
      for (final guide in geologyEmergencyGuides)
        GoRoute(
          path: '/belajar/${guide.learningSlug}',
          builder: (context, state) => EmergencyGuideDetailScreen(guide: guide),
        ),
      GoRoute(
        path: AppRoutes.volcanoTour,
        redirect: (_, _) => AppRoutes.mitigationVideo,
      ),
      GoRoute(
        path: AppRoutes.mitigationVideo,
        builder: (context, state) => const MitigationVideoScreen(),
      ),
      GoRoute(
        path: '/volunteer-tasks',
        builder: (context, state) => const VolunteerTasksScreen(),
      ),
      GoRoute(path: '/magma', builder: (context, state) => const MagmaScreen()),
      GoRoute(
        path: '/magma/:code',
        builder: (context, state) => MagmaScreen(
          volcanoCode: state.pathParameters['code'],
          publicationId: state.uri.queryParameters['publication'],
        ),
      ),
      GoRoute(
        path: '/magma-notifications',
        builder: (context, state) => const MagmaNotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingRegion,
        builder: (context, state) => const OnboardingRegionScreen(),
      ),
      GoRoute(
        path: AppRoutes.activity,
        builder: (context, state) => const ActivityScreen(),
      ),
      GoRoute(
        path: AppRoutes.assistant,
        builder: (context, state) => const AssistantScreen(),
      ),
      GoRoute(
        path: AppRoutes.statistics,
        builder: (context, state) => const StatisticsScreen(),
      ),
      GoRoute(
        path: AppRoutes.explore,
        builder: (context, state) => const ExploreScreen(),
      ),
      GoRoute(
        path: AppRoutes.community,
        builder: (context, state) => const CommunityFeedScreen(),
      ),
      GoRoute(
        path: AppRoutes.createPost,
        builder: (context, state) => const CreatePostScreen(),
      ),
      GoRoute(
        path: AppRoutes.postDetail,
        builder: (context, state) {
          final post = state.extra as CommunityPost;
          return PostDetailScreen(post: post);
        },
      ),
      GoRoute(
        path: '/community/:id',
        builder: (context, state) {
          if (state.extra is CommunityPost) {
            return PostDetailScreen(post: state.extra as CommunityPost);
          }
          return const CommunityFeedScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.evacuation,
        builder: (context, state) => const EvacuationScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.guides,
        builder: (context, state) => const EmergencyGuidesScreen(),
      ),
      GoRoute(
        path: AppRoutes.guideDetail,
        builder: (context, state) {
          final guide = state.extra as EmergencyGuide;
          return EmergencyGuideDetailScreen(guide: guide);
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => LoginScreen(
          returnLocation: safeReturnLocation(state.uri.queryParameters['next']),
        ),
      ),
      GoRoute(
        path: AppRoutes.family,
        builder: (context, state) => const FamilyScreen(),
      ),
      GoRoute(
        path: AppRoutes.moderation,
        builder: (context, state) => const ModerationScreen(),
      ),
      GoRoute(
        path: AppRoutes.bmkgQuakes,
        builder: (context, state) => const BmkgQuakesScreen(),
      ),
      GoRoute(
        path: AppRoutes.connectionLost,
        builder: (context, state) => AppStateScreen(
          state: AppSystemState.connectionLost,
          onRetry: state.extra is VoidCallback
              ? state.extra as VoidCallback
              : null,
        ),
      ),
    ],

    errorBuilder: (context, state) =>
        const AppStateScreen(state: AppSystemState.notFound),
  );
  ref.onDispose(router.dispose);
  return router;
});
