/// Compile-time environment configuration.
///
/// Values are provided with `--dart-define-from-file=.env` so that no
/// credentials are committed to source control.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Optional `host:port` HTTP proxy for security testing only. Empty in
  /// normal builds, so production traffic is never routed anywhere. Set with
  /// `--dart-define=PROXY=10.0.2.2:8080` to route all traffic through an
  /// intercepting proxy (e.g. Burp) on the emulator's host.
  static const proxy = String.fromEnvironment('PROXY');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
