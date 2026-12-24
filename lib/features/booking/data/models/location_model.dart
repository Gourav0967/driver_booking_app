import 'package:driver_booking_app/features/booking/domain/entities/location_entity.dart';

class LocationModel extends LocationEntity {
  new({required super.label, required super.lat, required super.lng});
  factory LocationModel.fromEntity(LocationEntity location){
    return LocationModel(label: location.label, lat: location.lat, lng: location.lng);
  }
  Map<String,dynamic> toJson(){
    return {
      'lat':lat,
      'label':label,
      'lng':lng
    };
  }
}