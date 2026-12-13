import 'app_routes.dart';

String? safeReturnLocation(String? value) {
  if (value == null || value.isEmpty || value.contains('\\')) return null;
  final uri = Uri.tryParse(value);
  if (uri == null || uri.hasScheme || uri.hasAuthority || uri.hasFragment) {
    return null;
  }
  const destinations = {
    AppRoutes.activity,
    AppRoutes.onboardingRegion,
    AppRoutes.statistics,
    AppRoutes.explore,
    AppRoutes.community,
    AppRoutes.createPost,
    AppRoutes.profile,
    AppRoutes.evacuation,
    AppRoutes.guides,
    AppRoutes.assistant,
    AppRoutes.family,
    AppRoutes.moderation,
    AppRoutes.bmkgQuakes,
    AppRoutes.connectionLost,
    AppRoutes.volcanoTour,
    AppRoutes.mitigationVideo,
    '/magma',
    '/magma-notifications',
    '/volunteer-tasks',
    '/belajar/gunung-api',
    '/belajar/gempa-bumi',
    '/belajar/tsunami',
    '/belajar/gerakan-tanah',
  };
  if (uri.path == AppRoutes.guideDetail) return AppRoutes.guides;
  if (uri.path == AppRoutes.postDetail) return AppRoutes.community;
  if (!destinations.contains(uri.path) &&
      !RegExp(r'^/magma/[A-Z0-9]{2,10}$').hasMatch(uri.path) &&
      !RegExp(r'^/community/[a-zA-Z0-9-]+$').hasMatch(uri.path)) {
    return null;
  }
  return uri.toString();
}

String? authenticationRedirect({
  required bool isAuthenticated,
  required Uri location,
}) {
  final opening = location.path == AppRoutes.onboarding;
  final login = location.path == AppRoutes.login;
  if (!isAuthenticated && !opening && !login) {
    return Uri(
      path: AppRoutes.login,
      queryParameters: {'next': ?safeReturnLocation(location.toString())},
    ).toString();
  }
  if (isAuthenticated && (opening || login)) {
    return safeReturnLocation(location.queryParameters['next']) ??
        AppRoutes.activity;
  }
  return null;
}
