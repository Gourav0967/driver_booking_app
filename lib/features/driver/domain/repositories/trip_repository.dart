import 'package:driver_booking_app/features/driver/domain/entities/trip_response_entity.dart';

abstract class TripRepository {
  Future<List<TripResponseEntity>> getTrips();
  Future<String> updateTripStatus({required String bookingId, required String status})
;}