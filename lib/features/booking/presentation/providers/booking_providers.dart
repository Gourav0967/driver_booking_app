import 'package:driver_booking_app/core/network/dio_client.dart';
import 'package:driver_booking_app/features/booking/data/repositories/booking_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bookingRepositoryProvider = Provider((ref){
  final dio = ref.watch(dioProvider);
  return BookingRepositoryImpl(dio);
});