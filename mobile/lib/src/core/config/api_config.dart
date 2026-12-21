/// Runtime API configuration.
/// Offline demos use mock data unless a live API URL is supplied.
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'TASKLY_API_BASE_URL',
    defaultValue: '',
  );
  static const bool useMockData = baseUrl == '';
}
