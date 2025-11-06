/// Lightweight service to allow non-UI code (eg network interceptors)
/// to trigger an app-level redirect to the login screen without
/// creating an import cycle with `main.dart`.
class AuthRedirect {
  static void Function()? _handler;

  /// Set the handler (typically from UI code that has access to a
  /// Navigator / GlobalKey). The handler should perform navigation to
  /// the login (or any unauthenticated) route.
  static void setHandler(void Function() handler) => _handler = handler;

  /// Trigger the registered handler if present.
  static void trigger() {
    try {
      _handler?.call();
    } catch (_) {
      // Swallow errors; navigation may not be available in tests.
    }
  }
}
