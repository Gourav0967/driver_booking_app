
import 'dart:async';

import 'package:driver_booking_app/core/network/dio_client.dart';
import 'package:driver_booking_app/features/driver/domain/entities/driver_login_request_entity.dart';
import 'package:driver_booking_app/features/driver/domain/entities/driver_login_response.dart';
import 'package:driver_booking_app/features/driver/domain/entities/driver_verify_otp_entity.dart';
import 'package:driver_booking_app/features/driver/presentation/providers/driver_login_prividers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
final driverLoginControlller = AsyncNotifierProvider<DriverLoginControllers,DriverLoginResponse?>(DriverLoginControllers.new);
class DriverLoginControllers extends AsyncNotifier<DriverLoginResponse?> {
  @override
  FutureOr<DriverLoginResponse?> build() {
    return null;
  }
  Future<String> requestOtp(DriverLoginRequestEntity request) async {
    state = AsyncLoading();
    try {
      final message = await ref.read(driverLoginRepositoryProvider).requestOtp(request);
      state = AsyncData(null);
      return message;
    } catch (e,stackTrace) {
      state = AsyncError(e, stackTrace);
      rethrow;
    }
  }

  Future<DriverLoginResponse> verifyOtp(DriverVerifyOtpEntity request) async {
    state = AsyncLoading();
    try {
      final res = await ref.read(driverLoginRepositoryProvider).verifyOTP(request);
      await ref.read(secureStorageProvider).saveDriverToke(res.accessToken);
      state = AsyncData(res);
      return res;
    } catch (e, stackTrace) {
      state= AsyncError(e,stackTrace);
      rethrow;
    }
  }
}