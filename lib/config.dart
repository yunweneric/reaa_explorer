/// STAGE 3: the app holds only public configuration. No secrets.
class AppConfig {
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://api.devfest-demo.invalid',
  );
}
