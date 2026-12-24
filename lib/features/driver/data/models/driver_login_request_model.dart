import 'package:driver_booking_app/features/driver/domain/entities/driver_login_request_entity.dart';

class DriverLoginRequestModel extends DriverLoginRequestEntity {
  new({required super.phone});

  factory DriverLoginRequestModel.fromEntity(DriverLoginRequestEntity entity){
    return DriverLoginRequestModel(phone: entity.phone);
  }
  Map<String,dynamic> toJson(){
    return {
      'phone': phone
    };
  }
}