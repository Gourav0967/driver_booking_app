import 'package:driver_booking_app/features/driver/data/models/driver_location_model.dart';
import 'package:driver_booking_app/features/driver/domain/entities/trip_response_entity.dart';

class TripResponseModel extends TripResponseEntity {
  new({
    required super.trackingTOken,
    super.pickupAt,
    super.updatedAt,
    required super.status,
    required super.guestName,
    required super.reference,
    required super.id,
    required super.guestPhone,
    required super.driverId,
    required super.drop,
    required super.pickup,
    super.createdAt,
  });
  factory TripResponseModel.fromEntity(TripResponseEntity entity) {
    return TripResponseModel(
      trackingTOken: entity.trackingTOken,
      status: entity.status,
      guestName: entity.guestName,
      reference: entity.reference,
      id: entity.id,
      guestPhone: entity.guestPhone,
      driverId: entity.driverId,
      drop: entity.drop,
      pickup: entity.pickup,
    );
  }
  factory TripResponseModel.fromJson(Map<String, dynamic> json) {
    return TripResponseModel(
      trackingTOken: json['tracking_token'] ?? '',
      pickupAt: DateTime.tryParse(json['pickup_at'] ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? ''),
      status: json['status'] ?? '',
      guestName: json['guest_name'] ?? '',
      reference: json['reference'] ?? '',
      id: json['id'] ?? '',
      guestPhone: json['guest_phone'],
      driverId: json['driverId'],
      drop: DriverlocationModel.fromJson(
        Map<String, dynamic>.from(json['drop']),
      ),
      pickup: DriverlocationModel.fromJson(
        Map<String, dynamic>.from(json['pickup']),
      ),
      createdAt: DateTime.tryParse(json['createdAt']),
    );
  }
}
