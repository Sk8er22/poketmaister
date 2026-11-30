// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_routes.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $consoleRoute,
  $bottomNavigationPageData,
  $settingsRoute,
  $loginRoute,
];

RouteBase get $consoleRoute => GoRouteData.$route(
  path: '/console',
  name: 'ConsolePage',
  hasOverriddenOnExit: false,
  parentNavigatorKey: ConsoleRoute.$parentNavigatorKey,
  factory: $ConsoleRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'environments',
      name: 'ConsoleEnvironmentsPage',
      hasOverriddenOnExit: false,
      parentNavigatorKey: ConsoleEnvironmentsRoute.$parentNavigatorKey,
      factory: $ConsoleEnvironmentsRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'logins',
      name: 'ConsoleLoginsPage',
      hasOverriddenOnExit: false,
      parentNavigatorKey: ConsoleLoginsRoute.$parentNavigatorKey,
      factory: $ConsoleLoginsRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'qa-configs',
      name: 'ConsoleQaConfigsPage',
      hasOverriddenOnExit: false,
      parentNavigatorKey: ConsoleQaConfigRoute.$parentNavigatorKey,
      factory: $ConsoleQaConfigRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'deeplinks',
      name: 'ConsoleDeeplinksPage',
      hasOverriddenOnExit: false,
      parentNavigatorKey: ConsoleDeeplinksRoute.$parentNavigatorKey,
      factory: $ConsoleDeeplinksRoute._fromState,
    ),
  ],
);

mixin $ConsoleRoute on GoRouteData {
  static ConsoleRoute _fromState(GoRouterState state) => const ConsoleRoute();

  @override
  String get location => GoRouteData.$location('/console');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ConsoleEnvironmentsRoute on GoRouteData {
  static ConsoleEnvironmentsRoute _fromState(GoRouterState state) =>
      const ConsoleEnvironmentsRoute();

  @override
  String get location => GoRouteData.$location('/console/environments');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ConsoleLoginsRoute on GoRouteData {
  static ConsoleLoginsRoute _fromState(GoRouterState state) =>
      const ConsoleLoginsRoute();

  @override
  String get location => GoRouteData.$location('/console/logins');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ConsoleQaConfigRoute on GoRouteData {
  static ConsoleQaConfigRoute _fromState(GoRouterState state) =>
      const ConsoleQaConfigRoute();

  @override
  String get location => GoRouteData.$location('/console/qa-configs');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ConsoleDeeplinksRoute on GoRouteData {
  static ConsoleDeeplinksRoute _fromState(GoRouterState state) =>
      const ConsoleDeeplinksRoute();

  @override
  String get location => GoRouteData.$location('/console/deeplinks');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $bottomNavigationPageData => StatefulShellRouteData.$route(
  restorationScopeId: BottomNavigationPageData.$restorationScopeId,
  navigatorContainerBuilder:
      BottomNavigationPageData.$navigatorContainerBuilder,
  factory: $BottomNavigationPageDataExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/articles',
          name: 'ArticlesPage',
          hasOverriddenOnExit: false,
          factory: $ArticlesRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: ':aid',
              name: 'ArticleDetailPage',
              hasOverriddenOnExit: false,
              factory: $ArticleDetailRoute._fromState,
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/blank',
          name: 'BlankPage',
          hasOverriddenOnExit: false,
          factory: $BlankRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: ':aid',
              name: 'ArticleBlankDetailPage',
              hasOverriddenOnExit: false,
              parentNavigatorKey: ArticleBlankDetailRoute.$parentNavigatorKey,
              factory: $ArticleBlankDetailRoute._fromState,
            ),
          ],
        ),
      ],
    ),
  ],
);

extension $BottomNavigationPageDataExtension on BottomNavigationPageData {
  static BottomNavigationPageData _fromState(GoRouterState state) =>
      const BottomNavigationPageData();
}

mixin $ArticlesRoute on GoRouteData {
  static ArticlesRoute _fromState(GoRouterState state) => const ArticlesRoute();

  @override
  String get location => GoRouteData.$location('/articles');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ArticleDetailRoute on GoRouteData {
  static ArticleDetailRoute _fromState(GoRouterState state) =>
      ArticleDetailRoute(
        aid: state.pathParameters['aid']!,
        url: state.uri.queryParameters['url'],
      );

  ArticleDetailRoute get _self => this as ArticleDetailRoute;

  @override
  String get location => GoRouteData.$location(
    '/articles/${Uri.encodeComponent(_self.aid)}',
    queryParams: {if (_self.url != null) 'url': _self.url},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $BlankRoute on GoRouteData {
  static BlankRoute _fromState(GoRouterState state) => const BlankRoute();

  @override
  String get location => GoRouteData.$location('/blank');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ArticleBlankDetailRoute on GoRouteData {
  static ArticleBlankDetailRoute _fromState(GoRouterState state) =>
      ArticleBlankDetailRoute(
        aid: state.pathParameters['aid']!,
        url: state.uri.queryParameters['url'],
      );

  ArticleBlankDetailRoute get _self => this as ArticleBlankDetailRoute;

  @override
  String get location => GoRouteData.$location(
    '/blank/${Uri.encodeComponent(_self.aid)}',
    queryParams: {if (_self.url != null) 'url': _self.url},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $settingsRoute => GoRouteData.$route(
  path: '/settings',
  name: 'SettingsPage',
  hasOverriddenOnExit: false,
  factory: $SettingsRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'account-details',
      name: 'AccountDetailsPage',
      hasOverriddenOnExit: false,
      factory: $AccountDetailsRoute._fromState,
    ),
  ],
);

mixin $SettingsRoute on GoRouteData {
  static SettingsRoute _fromState(GoRouterState state) => const SettingsRoute();

  @override
  String get location => GoRouteData.$location('/settings');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $AccountDetailsRoute on GoRouteData {
  static AccountDetailsRoute _fromState(GoRouterState state) =>
      AccountDetailsRoute(name: state.uri.queryParameters['name']);

  AccountDetailsRoute get _self => this as AccountDetailsRoute;

  @override
  String get location => GoRouteData.$location(
    '/settings/account-details',
    queryParams: {if (_self.name != null) 'name': _self.name},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $loginRoute => GoRouteData.$route(
  path: '/login',
  name: 'LoginPage',
  hasOverriddenOnExit: false,
  parentNavigatorKey: LoginRoute.$parentNavigatorKey,
  factory: $LoginRoute._fromState,
);

mixin $LoginRoute on GoRouteData {
  static LoginRoute _fromState(GoRouterState state) => const LoginRoute();

  @override
  String get location => GoRouteData.$location('/login');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
