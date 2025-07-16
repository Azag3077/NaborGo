import 'package:flutter/material.dart';

/// Global route observer.
/// Currently not in use. Make as deprecated.
@Deprecated('Currently not in use. Use the one in main.dart')
final routeObserver = RouteObserver<ModalRoute<void>>();

/// Stores the name of the current active route.
String? currentRouteName;

/// Custom observer to track navigation events and update [currentRouteName].
class TrackingRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  void _setCurrentRoute(Route<dynamic>? route) {
    if (route is PageRoute) {
      currentRouteName = route.settings.name;
    }
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    _setCurrentRoute(route);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _setCurrentRoute(newRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    _setCurrentRoute(previousRoute);
  }
}
