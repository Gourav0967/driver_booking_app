import 'package:dio/dio.dart';
import 'package:driver_booking_app/features/tracking/data/tracking_repository.dart';
import 'package:driver_booking_app/features/tracking/presentation/tracking_controller.dart';
import 'package:driver_booking_app/features/tracking/presentation/tracking_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('Token entry validates input and stops on missing booking', (
    tester,
  ) async {
    final dio = Dio();
    var requests = 0;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests++;
          expect(options.path, '/track/abc');
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response(requestOptions: options, statusCode: 404),
            ),
          );
        },
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          trackingRepositoryProvider.overrideWithValue(TrackingRepository(dio)),
        ],
        child: const MaterialApp(home: TrackingScreen()),
      ),
    );
    await tester.tap(find.text('Track my driver'));
    await tester.pump();
    expect(find.text('Enter a tracking token'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), ' abc ');
    await tester.tap(find.text('Track my driver'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Booking not found'), findsOneWidget);
    await tester.pump(const Duration(seconds: 20));
    expect(requests, 1);
  });

  testWidgets(
    'Polls through missing GPS and outage, then stops on completion',
    (tester) async {
      var calls = 0;
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            calls++;
            if (calls == 3) {
              handler.reject(DioException(requestOptions: options));
              return;
            }
            handler.resolve(
              Response(
                requestOptions: options,
                data: <String, dynamic>{
                  'reference': 'REF',
                  'status': calls == 4 ? 'completed' : 'on_the_way',
                  'pickup': {'lat': 1, 'lng': 2, 'label': 'Start'},
                  'drop': {'lat': 3, 'lng': 4, 'label': 'End'},
                  'location': calls == 1
                      ? null
                      : {
                          'latitude': 12.5,
                          'longitude': 77,
                          'recordedAt': '2026-01-01T00:00:00Z',
                        },
                },
              ),
            );
          },
        ),
      );
      final container = ProviderContainer(
        overrides: [
          trackingRepositoryProvider.overrideWithValue(TrackingRepository(dio)),
        ],
      );
      addTearDown(container.dispose);
      final provider = trackingProvider('abc');
      container.listen(provider, (_, _) {});
      TrackingState current() => container.read(provider).requireValue;
      await tester.pump(const Duration(milliseconds: 1));
      expect(current().trip!.position, isNull);
      const interval = Duration(seconds: 7);
      await tester.pump(interval);
      expect(current().trip!.position!.lat, 12.5);
      expect(current().trip!.recordedAt!.toUtc(), DateTime.utc(2026));
      await tester.pump(interval);
      expect(current().message, isNotNull);
      expect(current().trip!.position!.lng, 77);
      await tester.pump(interval);
      expect(current().trip!.status, 'completed');
      expect(current().message, isNull);
      await tester.pump(interval);
      expect(calls, 4);
    },
  );
}
