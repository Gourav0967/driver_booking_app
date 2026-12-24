import 'package:driver_booking_app/app/router.dart';
import 'package:flutter/material.dart';

class DriverBookingApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: "Driver Booking",
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,      
    );
  }
}