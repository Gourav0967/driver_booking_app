import 'package:dio/dio.dart';
import 'package:driver_booking_app/core/network/api_endpoints.dart';
import 'package:driver_booking_app/features/driver/data/models/driver_location_request_model.dart';

class DriverLocationRemoteDatasource {
  final Dio _dio;
  const DriverLocationRemoteDatasource(this._dio);

  Future<void> updateLocation(DriverLocationRequestModel reques, String bookingId)async{
    try {
     await _dio.post(ApiEndpoints.locationUpdates(bookingId),data: reques.toJson());
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['detail'] ??
            e.message ??
            'Unable to update driver location',
      );
    }
  }
}