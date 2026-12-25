import 'package:driver_booking_app/features/booking/data/models/booking_response_model.dart';
import 'package:driver_booking_app/features/booking/data/models/bokking_request_model.dart';
import 'package:driver_booking_app/features/booking/domain/entities/location_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Booking request preserves both map points and pickup time', () {
    final request = BokkingRequestModel(
      guestName: 'Test Guest',
      guestPhone: '+919000000000',
      pickup: const LocationEntity(label: 'Station', lat: 19.1, lng: 72.8),
      drop: const LocationEntity(label: 'Airport', lat: 19.2, lng: 72.9),
      pickupAt: DateTime.utc(2026, 12, 25, 10),
    );
    expect(request.toJson(), {
      'guestName': 'Test Guest',
      'guestPhone': '+919000000000',
      'pickup': {'label': 'Station', 'lat': 19.1, 'lng': 72.8},
      'drop': {'label': 'Airport', 'lat': 19.2, 'lng': 72.9},
      'pickupAt': '2026-12-25T10:00:00.000Z',
    });
  });

  test(
    'Confirmation maps API reference, tracking token and driver details',
    () {
      final booking = BookingResponseModel.fromJson({
        'id': 'booking-1',
        'reference': 'DRV-123',
        'trackingToken': 'guest-token',
        'status': 'driver_assigned',
        'driver': {
          'id': 'driver-2',
          'name': 'Amit',
          'phone': '+919000000002',
          'vehicleNumber': 'MH12CD5678',
        },
      });
      expect(booking.bookingId, 'booking-1');
      expect(booking.bookingReference, 'DRV-123');
      expect(booking.trackingToken, 'guest-token');
      expect(booking.driver.driverId, 'driver-2');
      expect(booking.driver.vehicleNumber, 'MH12CD5678');
    },
  );
}
