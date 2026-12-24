
import 'package:driver_booking_app/features/driver/domain/entities/driver_location_entity.dart';

class TripResponseEntity {
  final String trackingTOken;
  final DateTime? pickupAt;
  final DateTime? updatedAt;
  final String status;
  final String guestName;
  final String reference;
  final String id;
  final String guestPhone;
  final String driverId;
  final DriverLocationEntity drop;
  final DriverLocationEntity pickup;
  final DateTime? createdAt;

  new({
    required this.trackingTOken,
    required this.pickupAt,
    required this.updatedAt,
    required this.status,
    required this.guestName,
    required this.reference,
    required this.id,
    required this.guestPhone,
    required this.driverId,
    required this.drop,
    required this.pickup,
    required this.createdAt,
  });
}
