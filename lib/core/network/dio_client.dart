import 'package:dio/dio.dart';
import 'package:driver_booking_app/core/config/app_config.dart';
import 'package:driver_booking_app/core/storage/secure_storage_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final secureStorageProvider = Provider<SecureStorageService>((ref){
  return SecureStorageService(flutterSecureStorage: const FlutterSecureStorage());
});

final dioProvider = Provider<Dio>((ref){
  final storage = ref.watch(secureStorageProvider);
  final dio = Dio(
    BaseOptions(baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(
      seconds: 1
    ),
    receiveTimeout: Duration(seconds: 15),
    sendTimeout: Duration(seconds: 15),
    headers: {
      'Content-Type':'application/json',
      'Accept': 'application/json'
    }
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (options.path.startsWith('/track/')) {
          handler.next(options);
          return;
        }
        final driverToken = await storage.getDriverToken();
        if(driverToken != null && driverToken.isNotEmpty){
          options.headers['Authorization'] = 'Bearer $driverToken';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.requestOptions.path.startsWith('/track/')) {
          handler.next(error);
          return;
        }
        debugPrint("========================Error ===========================");
        debugPrint("Status Code: ${error.response?.statusCode}");
        debugPrint("Error: ${error.message}");
        debugPrint("Message: ${error.error}");
        handler.next(error);
      },
    )
  );
  ref.onDispose(dio.close);
  return dio;
});