import 'package:driver_booking_app/features/driver/domain/entities/driver_login_response.dart';

class DriverLoginResonseModel extends DriverLoginResponse {
  new({
    required super.accessToken,
    required super.driverId,
    required super.driverName,
  });

  factory DriverLoginResonseModel.fromJson(Map<String, dynamic> json) {
    return DriverLoginResonseModel(
      accessToken: json['accessToken'] ?? '',
      driverId: json['driverId'] ?? '',
      driverName: json['driverName'] ?? '',
    );
  }
}
