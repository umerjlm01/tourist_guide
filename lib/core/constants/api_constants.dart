/// API and endpoint constants
class ApiConstants {
  ApiConstants._();

  // Base URLs — swap to a real API endpoint here
  static const String baseUrl = 'https://tourist-guide-api.mock.io/api/v1';

  // Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String signupEndpoint = '/auth/signup';
  static const String destinationsEndpoint = '/destinations';
  static const String categoriesEndpoint = '/categories';
  static const String reviewsEndpoint = '/reviews';

  // Timeouts
  static const int connectTimeoutMs = 15000;
  static const int receiveTimeoutMs = 15000;

  // Headers
  static const String contentType = 'application/json';
  static const String accept = 'application/json';
  static const String authorization = 'Authorization';
  static const String bearer = 'Bearer';
}
