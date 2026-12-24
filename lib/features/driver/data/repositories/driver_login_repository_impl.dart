import 'package:driver_booking_app/features/driver/data/models/driver_login_request_model.dart';
import 'package:driver_booking_app/features/driver/data/models/driver_verify_otp_model.dart';
import 'package:driver_booking_app/features/driver/data/remote_datasource/driver_login_datasource.dart';
import 'package:driver_booking_app/features/driver/domain/entities/driver_login_request_entity.dart';
import 'package:driver_booking_app/features/driver/domain/entities/driver_login_response.dart';
import 'package:driver_booking_app/features/driver/domain/entities/driver_verify_otp_entity.dart';
import 'package:driver_booking_app/features/driver/domain/repositories/driver_login_repository.dart';

final class DriverLoginRepositoryImpl implements DriverLoginRepository {
  final DriverLoginDatasource _datasource;
  const DriverLoginRepositoryImpl(this._datasource);
  @override
  Future<String> requestOtp(DriverLoginRequestEntity request) {
   return _datasource.sendOtp(DriverLoginRequestModel.fromEntity(request));
  }

  @override
  Future<DriverLoginResponse> verifyOTP(DriverVerifyOtpEntity request) {
   return _datasource.verifyOTP(DriverVerifyOtpModel.fromEntity(request));
  }
}