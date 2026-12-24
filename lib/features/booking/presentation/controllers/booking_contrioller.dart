import 'package:driver_booking_app/features/booking/data/models/booking_response_model.dart';
import 'package:driver_booking_app/features/booking/domain/entities/booking_request_entity.dart';
import 'package:driver_booking_app/features/booking/presentation/providers/booking_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bookingControllerProvider =
    AsyncNotifierProvider<BookingController, BookingResponseModel?>(
  BookingController.new,
);

class BookingController extends AsyncNotifier<BookingResponseModel?> {
  @override
  Future<BookingResponseModel?> build() async {
    return null;
  }

  Future<void> createBooking(BookingRequestEntity request) async {
    state = const AsyncLoading();

    try {
      final repository = ref.read(bookingRepositoryProvider);

      final result = await repository.createBooking(request);

      state = AsyncData(BookingResponseModel.fromEntity(result));
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  void resetBooking() {
    state = const AsyncData(null);
  }
}