import 'package:driver_booking_app/features/booking/domain/entities/booking_response_entity.dart';

class AssignedDriverModel extends AssignedDriverEntity {
  new({
    required super.driverId,
    required super.name,
    required super.phone,
    required super.vehicleNumber,
  });
  factory AssignedDriverModel.fromEntity(AssignedDriverEntity entity) {
    return AssignedDriverModel(
      driverId: entity.driverId,
      name: entity.name,
      phone: entity.phone,
      vehicleNumber: entity.vehicleNumber,
    );
  }
  factory AssignedDriverModel.fromJson(Map<String, dynamic> json) {
    return AssignedDriverModel(
      driverId: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      vehicleNumber: json['vehicleNumber']?.toString() ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'driverId': driverId,
      'name': name,
      'phone': phone,
      'vehicleNumber': vehicleNumber,
    };
  }
}

class BookingResponseModel extends BookingResponseEntity {
  new({
    required super.bookingId,
    required super.bookingReference,
    required super.driver,
    required super.status,
    required super.trackingToken,
  });
  factory BookingResponseModel.fromEntity(BookingResponseEntity entity) {
    return BookingResponseModel(
      bookingId: entity.bookingId,
      bookingReference: entity.bookingReference,
      driver: entity.driver,
      status: entity.status,
      trackingToken: entity.trackingToken,
    );
  }
  factory BookingResponseModel.fromJson(Map<String, dynamic> json) {
    return BookingResponseModel(
      bookingId: json['id']?.toString() ?? '',
      bookingReference: json['reference']?.toString() ?? '',
      driver: AssignedDriverModel.fromJson(
        json['driver'] as Map<String, dynamic>,
      ),
      status: json['status']?.toString() ?? '',
      trackingToken: json['trackingToken']?.toString() ?? '',
    );
  }
}
