/// STAGE 2 (still insecure): values injected at compile time.
/// Out of Git, but still compiled into libapp.so.
class AppConfig {
  static const apiUrl = String.fromEnvironment('API_URL');
  static const paymentApiKey = String.fromEnvironment('PAYMENT_API_KEY');
}
