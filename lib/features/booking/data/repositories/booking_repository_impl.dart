import 'package:dio/dio.dart';
import 'package:driver_booking_app/core/network/api_endpoints.dart';
import 'package:driver_booking_app/features/booking/data/models/bokking_request_model.dart';
import 'package:driver_booking_app/features/booking/data/models/booking_response_model.dart';
import 'package:driver_booking_app/features/booking/domain/entities/booking_request_entity.dart';
import 'package:driver_booking_app/features/booking/domain/entities/booking_response_entity.dart';
import 'package:driver_booking_app/features/booking/domain/repositories/booking_repository.dart';

final class BookingRepositoryImpl implements BookingRepository {
  final Dio _dio;

  const BookingRepositoryImpl(this._dio);
  @override
  Future<BookingResponseEntity> createBooking(BookingRequestEntity body)async {
    try {
      final res = await _dio.post(ApiEndpoints.bookings,data: BokkingRequestModel.fromEntity(body).toJson());
      return BookingResponseModel.fromJson(res.data as Map<String,dynamic>);
    } catch (e) {
      rethrow;
    }
  }
}