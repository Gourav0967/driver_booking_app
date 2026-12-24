import 'package:driver_booking_app/features/driver/data/models/driver_location_request_model.dart';
import 'package:driver_booking_app/features/driver/data/remote_datasource/driver_location_remote_datasource.dart';
import 'package:driver_booking_app/features/driver/domain/repositories/driver_location_repository.dart';

class DriverLocationRepositoryImpl implements DriverLocationRepository {
  final DriverLocationRemoteDatasource _datasource;
  const DriverLocationRepositoryImpl(this._datasource);
  @override
  Future<void> updateLocation({required String bookingId, required double latitude, required double longitude, required double accuracy}) {
  return _datasource.updateLocation(DriverLocationRequestModel(latitude: latitude, longitude: longitude, accurecy: accuracy),bookingId);
  }
}