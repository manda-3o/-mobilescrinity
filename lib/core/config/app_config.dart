class AppConfig {
  // Application metadata
  static const String appName = 'Scrinité';
  static const String appVersion = '1.0.0';

  // Legacy production base URL. Network code should use `ApiConfig.baseUrl`.
  static const String baseUrl = 'https://ton-backend-scrinite.com/api';
}

class ApiConfig {
  // Toggle to enable using local mock responses instead of a real backend
  static const bool useMock = true;

  // For local testing with Android emulator use 10.0.2.2:3000
  // For physical device on the same network, replace with your PC IP, e.g. http://192.168.1.42:3000
  // For production builds set the production host.
  static const String baseUrl = 'http://10.0.2.2:3000/api';
  static const String googleAuthUrl = '$baseUrl/auth/google';
  static const String facebookAuthUrl = '$baseUrl/auth/facebook';
  static const String githubAuthUrl = '$baseUrl/auth/github';
}
