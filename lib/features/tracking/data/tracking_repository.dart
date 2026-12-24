import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../booking/data/models/booking_response_model.dart';
import '../../booking/domain/entities/location_entity.dart';

class TrackingSnapshot {
  final String reference;
  final String status;
  final LocationEntity pickup, drop;
  final AssignedDriverModel? driver;
  final LocationEntity? position;
  final DateTime? recordedAt;

  TrackingSnapshot.fromJson(Map<String, dynamic> json)
    : reference = json['reference'] as String,
      status = json['status'] as String,
      pickup = _point(json['pickup']),
      drop = _point(json['drop']),
      driver = json['driver'] == null
          ? null
          : AssignedDriverModel.fromJson(json['driver']),
      position = json['location'] == null
          ? null
          : LocationEntity(
              label: 'Driver',
              lat: (json['location']['latitude'] as num).toDouble(),
              lng: (json['location']['longitude'] as num).toDouble(),
            ),
      recordedAt = DateTime.tryParse(json['location']?['recordedAt'] ?? '')
          ?.toLocal();

  static LocationEntity _point(Map<String, dynamic> data) => LocationEntity(
    label: data['label'],
    lat: (data['lat'] as num).toDouble(),
    lng: (data['lng'] as num).toDouble(),
  );
}

class TrackingRepository {
  final Dio dio;
  TrackingRepository(this.dio);

  Future<TrackingSnapshot> fetch(String token, CancelToken cancel) async {
    final response = await dio.get<Map<String, dynamic>>(
      ApiEndpoints.track(token),
      cancelToken: cancel,
    );
    return TrackingSnapshot.fromJson(response.data!);
  }
}
