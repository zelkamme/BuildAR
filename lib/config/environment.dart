class EnvironmentConfig {
  final String apiBaseUrl;

  const EnvironmentConfig({
    required this.apiBaseUrl,
  });
}

class AppEnvironments {
  // Замени на IP своего компа, где запущен mapps-gateway
  static const String _gatewayIp = '192.168.x.x'; // Впиши свой IP (команда ipconfig / ifconfig)
  static const String _port = '8080'; // Порт твоего Gateway

  static const EnvironmentConfig dev = EnvironmentConfig(
    apiBaseUrl: 'http://$_gatewayIp:$_port',
  );

  static const EnvironmentConfig current = dev;
}
