import 'package:driver_booking_app/features/driver/domain/entities/driver_location_request_entity.dart';

class DriverLocationRequestModel extends DriverLocationRequestEntity {
  new({
    required super.latitude,
    required super.longitude,
    required super.accurecy,
  });

  factory DriverLocationRequestModel.fromEntity(
    DriverLocationRequestEntity entity,
  ) {
    return DriverLocationRequestModel(
      latitude: entity.latitude,
      longitude: entity.longitude,
      accurecy: entity.accurecy,
    );
  }
  Map<String, dynamic> toJson() {
    return {"latitude": latitude, "longitude": longitude, "accuracy": accurecy};
  }
}
