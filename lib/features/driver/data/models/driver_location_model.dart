import 'package:driver_booking_app/features/driver/domain/entities/driver_location_entity.dart';

class DriverlocationModel extends DriverLocationEntity {
  new({required super.label, required super.lat, required super.lng});

  factory DriverlocationModel.fromJson(Map<String, dynamic> json) {
    return DriverlocationModel(
      label: json['label'] ?? '',
      lat: json['lat'] ?? 0,
      lng: json['lng']??0,
    );
  }
}
