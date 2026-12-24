import 'package:driver_booking_app/features/booking/domain/entities/location_entity.dart';

class BookingRequestEntity {
  final String guestName;
  final String guestPhone;
  final LocationEntity pickup;
  final LocationEntity drop;
  final DateTime pickupAt;

  const BookingRequestEntity({
    required this.drop,
    required this.guestName,
    required this.guestPhone,
    required this.pickup,
    required this.pickupAt
  });
}