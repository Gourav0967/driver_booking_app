class ApiEndpoints {
  ApiEndpoints._();

  static String track(String token) => '/track/${Uri.encodeComponent(token)}';
  static const String bookings = '/bookings';
  static const String requestOtp = '/driver/otp/request';
  static const String verifyOTP = '/driver/otp/verify';
  static const String trips = '/driver/trips';
  static String updateTripStatus(String bookingId) =>
      '/driver/trips/$bookingId/status';
  static String locationUpdates(String bookingId) =>
      '/driver/trips/$bookingId/location';
}
