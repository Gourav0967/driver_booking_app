class DriverLoginResponse {
  final String accessToken;
  final String driverId;
  final String driverName;

  const DriverLoginResponse({
    required this.accessToken,
    required this.driverId,
    required this.driverName,
  });
}
