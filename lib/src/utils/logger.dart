// ignore_for_file: avoid_print

/// Minimal logger — replace with your preferred logging package.
class DifyLogger {
  const DifyLogger({this.enabled = false});

  final bool enabled;

  void debug(String message) {
    if (enabled) print('[DifyClient] DEBUG: $message');
  }

  void error(String message, [Object? error]) {
    if (enabled) print('[DifyClient] ERROR: $message${error != null ? ' — $error' : ''}');
  }
}
