import 'package:driver_booking_app/features/driver/data/models/trip_response_model.dart';
import 'package:driver_booking_app/features/driver/presentation/controllers/trip_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../widgets/driver_trip_card.dart';

class DriverDashboardScreen extends ConsumerWidget {
  const DriverDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripsState = ref.watch(tripController);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Dashboard'),
        actions: [
          IconButton(
            onPressed: () {
              ref
                  .read(tripController.notifier)
                  .refreshTrips();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: tripsState.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 44),
                const SizedBox(height: 12),
                const Text('Unable to load your trips'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(tripController);
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (response) {
          final trips = response;

          final activeTrips = trips
              .where((trip) => trip.status != 'completed')
              .toList();

          return RefreshIndicator(
            onRefresh: () => ref
                .read(tripController.notifier)
                .refreshTrips(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Welcome, Driver',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: _DashboardSummaryCard(
                        title: 'Total Trips',
                        count: trips.length,
                        icon: Icons.directions_car,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DashboardSummaryCard(
                        title: 'Active Trips',
                        count: activeTrips.length,
                        icon: Icons.route,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                Text(
                  'My Assigned Trips',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),

                if (trips.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 50),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 56,
                          ),
                          SizedBox(height: 12),
                          Text('No trips assigned yet'),
                        ],
                      ),
                    ),
                  )
                else
                  ...trips.map(
                    (trip) => DriverTripCard(
                      trip: TripResponseModel.fromEntity(trip),
                      onTap: () {
                        context.push(
                          '/driver-trip/${trip.id}',
                          extra: trip,
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DashboardSummaryCard extends StatelessWidget {
  const _DashboardSummaryCard({
    required this.title,
    required this.count,
    required this.icon,
  });

  final String title;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon),
            const SizedBox(height: 12),
            Text(
              '$count',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(title),
          ],
        ),
      ),
    );
  }
}