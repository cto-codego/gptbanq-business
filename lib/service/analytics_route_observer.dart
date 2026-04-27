import 'package:gptbanqbusiness/service/analytics_service.dart';
import 'package:flutter/material.dart';

class AnalyticsRouteObserver extends NavigatorObserver {
  static const Set<String> _ignoredScreens = {
    'NoNetworkConnectionScreen',
  };

  String? _activeScreen;
  DateTime? _enteredAt;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _handleRouteChange(currentRoute: route, previousRoute: previousRoute);
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _handleRouteChange(currentRoute: previousRoute, previousRoute: route);
    super.didPop(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _handleRouteChange(currentRoute: newRoute, previousRoute: oldRoute);
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }

  void _handleRouteChange({
    required Route<dynamic>? currentRoute,
    required Route<dynamic>? previousRoute,
  }) {
    final currentScreen = _screenNameForRoute(currentRoute);
    if (currentScreen == null || _ignoredScreens.contains(currentScreen)) {
      return;
    }

    final now = DateTime.now();
    final durationMs =
        _enteredAt == null ? 0 : now.difference(_enteredAt!).inMilliseconds;
    final previousScreen = _screenNameForRoute(previousRoute) ?? _activeScreen;

    AnalyticsService.instance.trackScreenView(
      screen: currentScreen,
      previousScreen: previousScreen,
      durationMs: durationMs,
    );

    _activeScreen = currentScreen;
    _enteredAt = now;
  }

  String? _screenNameForRoute(Route<dynamic>? route) {
    if (route == null || route is! PageRoute<dynamic>) return null;

    final routeName = route.settings.name;
    if (routeName != null && routeName.isNotEmpty) {
      return routeName == '/' ? 'SplashScreen' : routeName;
    }

    final widgetName = _widgetNameForRoute(route);
    if (widgetName != null && widgetName.isNotEmpty) {
      return widgetName;
    }

    return route.runtimeType.toString();
  }

  String? _widgetNameForRoute(Route<dynamic> route) {
    final context = navigator?.context;
    if (context == null) return null;

    try {
      final dynamic dynamicRoute = route;
      final dynamic builder = dynamicRoute.builder;
      if (builder is WidgetBuilder) {
        final widget = builder(context);
        return widget.runtimeType.toString();
      }
    } catch (_) {
      // Ignore unnamed route builder lookup failures.
    }

    try {
      final dynamic dynamicRoute = route;
      final dynamic child = dynamicRoute.child;
      if (child is Widget) {
        return child.runtimeType.toString();
      }
    } catch (_) {
      // Ignore PageTransition child lookup failures.
    }

    return null;
  }
}