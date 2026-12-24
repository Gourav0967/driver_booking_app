import 'package:driver_booking_app/features/driver/domain/entities/driver_login_request_entity.dart';
import 'package:driver_booking_app/features/driver/domain/entities/driver_login_response.dart';
import 'package:driver_booking_app/features/driver/domain/entities/driver_verify_otp_entity.dart';

abstract class DriverLoginRepository {
Future<String> requestOtp(DriverLoginRequestEntity request);
Future<DriverLoginResponse> verifyOTP(DriverVerifyOtpEntity request);
}