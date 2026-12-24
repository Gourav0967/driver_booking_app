import 'package:driver_booking_app/features/driver/domain/entities/driver_verify_otp_entity.dart';

class DriverVerifyOtpModel extends DriverVerifyOtpEntity {
  new({required super.otp, required super.phone});

  factory DriverVerifyOtpModel.fromEntity(DriverVerifyOtpEntity entity){
    return DriverVerifyOtpModel(otp: entity.otp, phone: entity.phone);
  }

  Map<String,dynamic> toJson(){
    return {
      'phone':phone,
      'otp':otp
    };
  }
}