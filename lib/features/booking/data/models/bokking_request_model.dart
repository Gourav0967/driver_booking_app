import 'package:driver_booking_app/features/booking/data/models/location_model.dart';
import 'package:driver_booking_app/features/booking/domain/entities/booking_request_entity.dart';

 class BokkingRequestModel extends BookingRequestEntity {
  new({required super.drop, required super.guestName, required super.guestPhone, required super.pickup, required super.pickupAt});
  factory BokkingRequestModel.fromEntity(BookingRequestEntity entity){
    return BokkingRequestModel(drop:entity. drop, guestName: entity.guestName, guestPhone: entity.guestPhone, pickup: entity.pickup, pickupAt: entity.pickupAt);
  }

  Map<String,dynamic> toJson(){
    return {
      'guestName': guestName,
      'guestPhone': guestPhone,
      'pickup':LocationModel.fromEntity(pickup).toJson(),
      'drop':LocationModel.fromEntity(drop).toJson(),
      'pickupAt':pickupAt.toIso8601String()
    };
  }
}