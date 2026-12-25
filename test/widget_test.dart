import 'package:driver_booking_app/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Guest can open booking and sees required field errors', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: DriverBookingApp()));
    await tester.pumpAndSettle();
    expect(find.text('Continue as Driver'), findsOneWidget);
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    final confirm = find.text('Confirm Booking');
    await tester.ensureVisible(confirm);
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    for (final message in [
      'Name is required',
      'Enter a valid phone number',
      'Pickup location is required',
      'Drop location is required',
    ]) {
      expect(find.text(message), findsOneWidget);
    }
  });
}
