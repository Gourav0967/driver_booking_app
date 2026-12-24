import 'dart:async';

import 'package:driver_booking_app/features/driver/presentation/providers/driver_login_prividers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

class DriverGpsState {
  const DriverGpsState({
    this.isTracking = false,
    this.lastUpdated,
    this.error,
    this.latitude,
    this.longitude,
    this.accuracy,
  });

  final bool isTracking;
  final DateTime? lastUpdated;
  final String? error;
  final double? latitude;
  final double? longitude;
  final double? accuracy;

  DriverGpsState copyWith({
    bool? isTracking,
    DateTime? lastUpdated,
    String? error,
    double? latitude,
    double? longitude,
    double? accuracy,
    bool clearError = false,
  }) {
    return DriverGpsState(
      isTracking: isTracking ?? this.isTracking,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      error: clearError ? null : error ?? this.error,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
    );
  }
}

final driverLocationControllerProvider =
    NotifierProvider<DriverLocationController, DriverGpsState>(
  DriverLocationController.new,
);

class DriverLocationController extends Notifier<DriverGpsState> {
  Timer? _timer;
  bool _isSending = false;
  String? _bookingId;

  @override
  DriverGpsState build() {
    ref.onDispose(() {
      _timer?.cancel();
    });

    return const DriverGpsState();
  }

  Future<void> startTracking({
    required String bookingId,
  }) async {
    if (state.isTracking && _bookingId == bookingId) return;

    await stopTracking();

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Please enable device location services.');
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Location permission was denied.');
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Location permission is permanently denied. Enable it in app settings.',
        );
      }

      _bookingId = bookingId;

      state = state.copyWith(
        isTracking: true,
        clearError: true,
      );

      // Send the first location immediately.
      await _sendCurrentLocation();

      // Continue sending every 10 seconds.
      _timer = Timer.periodic(
        const Duration(seconds: 10),
        (_) => _sendCurrentLocation(),
      );
    } catch (e) {
      await stopTracking();
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<void> _sendCurrentLocation() async {
    if (_isSending || _bookingId == null || !state.isTracking) {
      return;
    }

    _isSending = true;

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      await ref.read(driverLocationRepositoryProvider).updateLocation(
            bookingId: _bookingId!,
            latitude: position.latitude,
            longitude: position.longitude,
            accuracy: position.accuracy,
          );

      state = state.copyWith(
        lastUpdated: DateTime.now(),
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      _isSending = false;
    }
  }

  Future<void> stopTracking() async {
    _timer?.cancel();
    _timer = null;
    _bookingId = null;
    _isSending = false;

    state = state.copyWith(isTracking: false);
  }
}
