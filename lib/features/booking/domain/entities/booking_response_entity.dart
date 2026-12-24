 class AssignedDriverEntity {
  final String driverId;
  final String name;
  final String phone;
  final String vehicleNumber;

  const AssignedDriverEntity({
    required this.driverId,
    required this.name,
    required this.phone,
    required this.vehicleNumber
  });
}

class BookingResponseEntity {
  final String bookingId;
  final String bookingReference;
  final String trackingToken;
  final String status;
  final AssignedDriverEntity driver;

  const BookingResponseEntity({
    required this.bookingId,
    required this.bookingReference,
    required this.driver,
    required this.status,
    required this.trackingToken
  });
}