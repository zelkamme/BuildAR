class EnvironmentConfig {
  final String apiBaseUrl;

  const EnvironmentConfig({
    required this.apiBaseUrl,
  });
}

class AppEnvironments {
  static const EnvironmentConfig dev = EnvironmentConfig(
    apiBaseUrl: 'https://api.example.com', // заменить на реальный URL бэкенда
  );

  static const EnvironmentConfig current = dev;
}
