abstract class DriverLocationRepository {
  Future<void> updateLocation({
    required String bookingId,
    required double latitude,
    required double longitude,
    required double accuracy,
  });
}