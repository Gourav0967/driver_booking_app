import 'package:driver_booking_app/features/driver/domain/trip_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Driver follows all four steps in order', () {
    var status = 'driver_assigned';
    for (final expected in [
      'on_the_way',
      'arrived_at_pickup',
      'trip_started',
      'completed',
    ]) {
      expect(
        nextTripStatuses[status],
        expected,
        reason: 'Next step from $status',
      );
      status = expected;
    }
  });

  test('Completed, unassigned and unknown trips have no driver action', () {
    for (final status in ['completed', 'requested', 'unknown']) {
      expect(nextTripStatuses[status], isNull);
    }
  });
}
