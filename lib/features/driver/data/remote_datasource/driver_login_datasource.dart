import 'package:dio/dio.dart';
import 'package:driver_booking_app/core/network/api_endpoints.dart';
import 'package:driver_booking_app/features/driver/data/models/driver_login_request_model.dart';
import 'package:driver_booking_app/features/driver/data/models/driver_login_resonse_model.dart';
import 'package:driver_booking_app/features/driver/data/models/driver_verify_otp_model.dart';
import 'package:flutter/cupertino.dart';

final class DriverLoginDatasource {
  final Dio _dio;
  const DriverLoginDatasource(this._dio);

  Future<String> sendOtp(DriverLoginRequestModel request) async {
    try {
      final res = await _dio.post(
        ApiEndpoints.requestOtp,
        data: request.toJson(),
      );
      return res.data['message']?.toString() ?? 'OTP Requested successfully';
    } on DioException catch (e, stackTrace) {
      debugPrint("================ Error =====================");
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      throw Exception(_extractError(e));
    }
  }

  Future<DriverLoginResonseModel> verifyOTP(DriverVerifyOtpModel request) async {
    try {
      final res = await _dio.post(ApiEndpoints.verifyOTP,data: request.toJson());
      return DriverLoginResonseModel.fromJson(Map<String,dynamic>.from(res.data));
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
      