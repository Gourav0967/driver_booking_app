import 'package:driver_booking_app/core/network/dio_client.dart';
import 'package:driver_booking_app/features/driver/data/remote_datasource/driver_location_remote_datasource.dart';
import 'package:driver_booking_app/features/driver/data/remote_datasource/driver_login_datasource.dart';
import 'package:driver_booking_app/features/driver/data/remote_datasource/trip_remote_datasource.dart';
import 'package:driver_booking_app/features/driver/data/repositories/driver_location_repository_impl.dart';
import 'package:driver_booking_app/features/driver/data/repositories/driver_login_repository_impl.dart';
import 'package:driver_booking_app/features/driver/data/repositories/trip_repository_impl.dart';
import 'package:driver_booking_app/features/driver/domain/repositories/driver_location_repository.dart';
import 'package:driver_booking_app/features/driver/domain/repositories/driver_login_repository.dart';
import 'package:driver_booking_app/features/driver/domain/repositories/trip_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final driverLoginDatasourceProvider = Provider<DriverLoginDatasource>((ref) {
  return DriverLoginDatasource(ref.watch(dioProvider));
});

final driverLoginRepositoryProvider = Provider<DriverLoginRepository>(
  (ref) => DriverLoginRepositoryImpl(ref.watch(driverLoginDatasourceProvider)),
);

final tripRemoteDataSource = Provider<TripRemoteDatasource>((ref){
  return TripRemoteDatasource(ref.watch(dioProvider));
});

final tripRepository = Provider<TripRepository>((ref){
  return TripRepositoryImpl(ref.watch(tripRemoteDataSource));
});
final driverLocationRemoteDatasource = Provider<DriverLocationRemoteDatasource>((ref){
  return DriverLocationRemoteDatasource(ref.watch(dioProvider));
});

final driverLocationRepositoryProvider = Provider<DriverLocationRepository>((ref)=> DriverLocationRepositoryImpl(ref.watch(driverLocationRemoteDatasource)));