// Значення приходять з env/dev.json або env/prod.json через --dart-define-from-file.
class Env {
  static const name = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
  static const appName = String.fromEnvironment('APP_NAME', defaultValue: 'Duneward DEV');
  static const enableLogging = bool.fromEnvironment('ENABLE_LOGGING', defaultValue: true);

  static bool get isDev => name == 'dev';
}
