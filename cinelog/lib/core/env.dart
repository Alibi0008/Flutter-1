/// Single compile-time environment configuration file (R36, R37, F5).
/// No other file in lib/ may call String.fromEnvironment or bool.fromEnvironment.
class Env {
  const Env._();

  static const String name = String.fromEnvironment(
    'ENV_NAME',
    defaultValue: 'dev',
  );

  static const bool useFakes = bool.fromEnvironment(
    'USE_FAKES',
    defaultValue: false,
  );

  static const String catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'api.tvmaze.com',
  );

  static const String watchlistHost = String.fromEnvironment(
    'WATCHLIST_HOST',
    defaultValue: '67a000000000000000000000.mockapi.io',
  );

  static const String watchlistBasePath = String.fromEnvironment(
    'WATCHLIST_BASE_PATH',
    defaultValue: '/api/v1',
  );

  static String get hostSummary => '$catalogueHost · $watchlistHost';
}
