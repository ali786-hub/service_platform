/// Runtime API configuration.
/// Keep [useMockData] true for instant offline MAD Lab demos; flip to false
/// once the FastAPI + Neon PostgreSQL backend is running.
class ApiConfig {
  static const bool useMockData = true;

  /// Android emulator maps host localhost to 10.0.2.2.
  static const String baseUrl = String.fromEnvironment(
    'TASKLY_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );
}
