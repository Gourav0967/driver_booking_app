import 'package:driver_booking_app/features/booking/domain/entities/booking_request_entity.dart';
import 'package:driver_booking_app/features/booking/domain/entities/booking_response_entity.dart';

abstract class BookingRepository {
  Future<BookingResponseEntity> createBooking(BookingRequestEntity body);
}