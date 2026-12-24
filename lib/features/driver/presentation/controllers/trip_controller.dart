import 'dart:async';

import 'package:driver_booking_app/features/driver/domain/entities/trip_response_entity.dart';
import 'package:driver_booking_app/features/driver/presentation/providers/driver_login_prividers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
final tripController = AsyncNotifierProvider<TripController,List<TripResponseEntity>>( TripController.new );
class TripController extends AsyncNotifier<List<TripResponseEntity>> {
  @override
  @override
FutureOr<List<TripResponseEntity>> build() async {
  debugPrint('🚀 TripController.build() started');
  try {
    final trips = await ref
        .watch(tripRepository)
        .getTrips()
        .timeout(const Duration(seconds: 15));
    debugPrint('✅ Trips loaded: ${trips.length}');
    return trips;
  } catch (e, st) {
    debugPrint('❌ Trips failed: $e\n$st');
    rethrow;
  }
}


  Future<void> refreshTrips() async {
    state = AsyncLoading();
    try {
      final res = await ref.read(tripRepository).getTrips();
      state = AsyncData(res);
    } catch (error,stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> updateStatus({
    required String bookingId,
    required String status
  }) async {
    await ref.read(tripRepository).updateTripStatus(
          bookingId: bookingId,
          status: status,
        );
    await refreshTrips();
  }
}
