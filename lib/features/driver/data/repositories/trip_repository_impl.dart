import 'package:driver_booking_app/features/driver/data/models/trip_response_model.dart';
import 'package:driver_booking_app/features/driver/data/remote_datasource/trip_remote_datasource.dart';
import 'package:driver_booking_app/features/driver/domain/entities/trip_response_entity.dart';
import 'package:driver_booking_app/features/driver/domain/repositories/trip_repository.dart';
import 'package:flutter/widgets.dart';

class TripRepositoryImpl implements TripRepository {
  final TripRemoteDatasource _datasource;
  const TripRepositoryImpl(this._datasource);
  @override
  Future<List<TripResponseEntity>> getTrips() async{
    try {
      final res = await _datasource.getTrips();
      final List<Map<String,dynamic>> trips = List<Map<String,dynamic>>.from(res['trips']) ;
      print("Trips: $trips");
      return trips.map((e)=> TripResponseModel.fromJson(e)).toList();
    } catch (e,stackTrace) {
      debugPrint("===================Error===================");
      debugPrint(stackTrace.toString());
      throw Exception(e);
    }
  }

  @override
  Future<String> updateTripStatus({required String bookingId, required String status}) async {
    try {
      final res = await _datasource.updateTripStatus(bookingId: bookingId, status: status);
      return res;
    } catch (e,stackTrace) {
      debugPrint("===================Error===================");
      debugPrint(stackTrace.toString());
      throw Exception(e);
    }
  }
}