import 'package:dio/dio.dart';
import 'package:driver_booking_app/core/network/api_endpoints.dart';
import 'package:flutter/widgets.dart';

class TripRemoteDatasource {
  final Dio _dio;
  new(this._dio);

  Future<Map<String,dynamic>> getTrips() async{
    try {
      final res = await _dio.get(ApiEndpoints.trips);
      return Map<String,dynamic>.from(res.data);
    } on DioException catch (e, stackTrace) {
      debugPrint("================ Error =====================");
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      throw Exception(_extractError(e));
    }
  }
  Future<String> updateTripStatus({
    required String bookingId,
    required String status
  }) async{
    try {
      final res = await _dio.post(ApiEndpoints.updateTripStatus(bookingId),data: {'status':status});
      return res.data['status']??status;
    } on DioException catch (e, stackTrace) {
      debugPrint("================ Error =====================");
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      throw Exception(_extractError(e));
    }
  }
  String _extractError(DioException error) {
    final data = error.response?.data;

    if (data is Map && data['detail'] != null) {
      return data['detail'].toString();
    }

    return error.message ?? 'Something went wrong';
  }
}