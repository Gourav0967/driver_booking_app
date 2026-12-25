import 'package:driver_booking_app/core/widgets/app_button.dart';
import 'package:driver_booking_app/features/booking/presentation/screens/booking_screen.dart';
import 'package:driver_booking_app/features/driver/presentation/screens/driver_dashboard.dart';
import 'package:driver_booking_app/features/driver/presentation/screens/driver_login_screen.dart';
import 'package:driver_booking_app/features/driver/presentation/screens/driver_trip_details_screen.dart';
import 'package:driver_booking_app/features/driver/presentation/screens/verify_otp_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/tracking/presentation/tracking_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => HomeScreen()),
    GoRoute(
      path: '/track',
      builder: (context, state) =>
          TrackingScreen(initialToken: state.extra as String?),
    ),
    GoRoute(path: '/booking', builder: (context, state) => BookingScreen()),
    GoRoute(
      path: '/driver-login',
      builder: (context, state) => DriverLoginScreen(),
    ),
    GoRoute(
      path: '/verify-otp',
      builder: (context, state) {
        final phone = state.extra as String;
        return DriverOtpScreen(phone: phone);
      },
    ),
    GoRoute(
      path: '/driver-dashboard',
      builder: (context, state) => DriverDashboardScreen(),
    ),
    GoRoute(
      path: '/driver-trip/:id',
      builder: (context, state) {
        return DriverTripDetailsScreen(tripId: state.pathParameters['id']!);
      },
    ),
  ],
  initialLocation: '/',
);

class HomeScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Driver Booking')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            const Text("Book a Driver", style: TextStyle(fontSize: 24)),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: AppButton(
                label: 'Continue as Guest',
                onPressed: () {
                  context.go('/booking');
                },
              ),
            ),
           
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: AppButton(
                label: 'Continue as Driver',
                onPressed: () {
                  context.go('/driver-login');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
