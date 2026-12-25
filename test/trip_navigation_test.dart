import 'package:driver_booking_app/features/driver/domain/entities/driver_location_entity.dart';
import 'package:driver_booking_app/features/driver/presentation/widgets/trip_navigation_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget screen(String status, Future<bool> Function(Uri) launch) =>
      MaterialApp(
        home: Scaffold(
          body: TripNavigationButton(
            status: status,
            pickup: const DriverLocationEntity(
              label: 'Station',
              lat: 19.1,
              lng: 72.8,
            ),
            drop: const DriverLocationEntity(
              label: 'Airport',
              lat: 19.2,
              lng: 72.9,
            ),
            openMaps: launch,
          ),
        ),
      );

  for (final (status, label, destination) in [
    ('driver_assigned', 'pickup', '19.1,72.8'),
    ('on_the_way', 'pickup', '19.1,72.8'),
    ('arrived_at_pickup', 'drop', '19.2,72.9'),
    ('trip_started', 'drop', '19.2,72.9'),
  ]) {
    testWidgets('$status opens driving directions to $label', (tester) async {
      final urls = <Uri>[];
      await tester.pumpWidget(
        screen(status, (uri) async {
          urls.add(uri);
          return true;
        }),
      );
      await tester.tap(find.text('Navigate to $label'));
      final url = urls.single;
      expect(url.origin, 'https://www.google.com');
      expect(url.path, '/maps/dir/');
      expect(url.queryParameters, {
        'api': '1',
        'destination': destination,
        'travelmode': 'driving',
        'dir_action': 'navigate',
      });
    });
  }
  testWidgets('Inactive trips hide directions', (tester) async {
    for (final status in ['completed', 'requested', 'unknown']) {
      await tester.pumpWidget(screen(status, (_) async => true));
      expect(find.textContaining('Navigate to'), findsNothing);
    }
  });
  testWidgets('Failed launch shows a message', (tester) async {
    await tester.pumpWidget(screen('on_the_way', (_) async => false));
    await tester.tap(find.text('Navigate to pickup'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not open Google Maps'), findsOneWidget);
  });
}
