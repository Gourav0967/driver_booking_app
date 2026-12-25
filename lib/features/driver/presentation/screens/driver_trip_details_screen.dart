import '../../domain/trip_status.dart';
import '../widgets/trip_navigation_button.dart';
import 'package:driver_booking_app/features/driver/data/models/trip_response_model.dart';
import 'package:driver_booking_app/features/driver/presentation/controllers/driver_location_controller.dart';
import 'package:driver_booking_app/features/driver/presentation/controllers/trip_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/widgets/app_button.dart';

class DriverTripDetailsScreen extends ConsumerStatefulWidget {
  const DriverTripDetailsScreen({required this.tripId, super.key});

  final String tripId;

  @override
  ConsumerState<DriverTripDetailsScreen> createState() =>
      _DriverTripDetailsScreenState();
}

class _DriverTripDetailsScreenState
    extends ConsumerState<DriverTripDetailsScreen> {
  bool _isUpdating = false;

  static const Map<String, String> _actionLabels = {
    'driver_assigned': 'Start journey to pickup',
    'on_the_way': 'Mark arrived at pickup',
    'arrived_at_pickup': 'Start trip',
    'trip_started': 'Complete trip',
  };

  Future<void> _updateStatus(TripResponseModel trip) async {
    final nextStatus = nextTripStatuses[trip.status];

    if (nextStatus == null) return;

    setState(() => _isUpdating = true);

    try {
      await ref
          .read(tripController.notifier)
          .updateStatus(bookingId: trip.id, status: nextStatus);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Trip status updated to ${_formatStatus(nextStatus)}'),
        ),
      );
      final gpsController = ref.read(driverLocationControllerProvider.notifier);

      if (nextStatus == 'on_the_way') {
        await gpsController.startTracking(bookingId: trip.id);
      }

      if (nextStatus == 'completed') {
        await gpsController.stopTracking();
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  String _formatStatus(String status) {
    return status
        .split('_')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final tripsState = ref.watch(tripController);
    return Scaffold(
      appBar: AppBar(title: const Text('Trip Details')),
      body: tripsState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            Center(child: Text('Unable to load trip: $error')),
        data: (response) {
          TripResponseModel? trip;

          for (final item in response) {
            if (item.id == widget.tripId) {
              trip = TripResponseModel.fromEntity(item);
              break;
            }
          }

          if (trip == null) {
            return const Center(child: Text('Trip not found'));
          }

          return _buildDetails(context, trip);
        },
      ),
    );
  }

  Widget _buildDetails(BuildContext context, TripResponseModel trip) {
    final gpsState = ref.watch(driverLocationControllerProvider);

    final nextStatus = nextTripStatuses[trip.status];
    final isCompleted = trip.status == 'completed';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: ListTile(
            leading: Icon(
              gpsState.isTracking ? Icons.location_on : Icons.location_off,
              color: gpsState.isTracking ? Colors.green : Colors.grey,
            ),
            title: Text(
              gpsState.isTracking
                  ? 'Live location sharing active'
                  : 'Location sharing inactive',
            ),
            subtitle: Text(
              gpsState.error ??
                  (gpsState.lastUpdated == null
                      ? 'Waiting for location'
                      : 'Last updated: ${gpsState.lastUpdated}'),
            ),
          ),
        ),

        Text(trip.reference, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),

        Chip(label: Text(_formatStatus(trip.status))),

        const SizedBox(height: 24),

        _DetailSection(
          title: 'Guest Information',
          children: [
            _DetailRow(
              icon: Icons.person_outline,
              label: 'Guest name',
              value: trip.guestName,
            ),
            _DetailRow(
              icon: Icons.phone_outlined,
              label: 'Phone',
              value: trip.guestPhone,
            ),
          ],
        ),

        const SizedBox(height: 20),

        _DetailSection(
          title: 'Trip Locations',
          children: [
            _DetailRow(
              icon: Icons.trip_origin,
              label: 'Pickup',
              value: trip.pickup.label,
            ),
            _DetailRow(
              icon: Icons.location_on_outlined,
              label: 'Drop',
              value: trip.drop.label,
            ),
          ],
        ),

        const SizedBox(height: 20),
        _TripMap(trip: trip, gpsState: gpsState),
        TripNavigationButton(
          status: trip.status,
          pickup: trip.pickup,
          drop: trip.drop,
        ),

        const SizedBox(height: 20),

        _DetailSection(
          title: 'Schedule',
          children: [
            _DetailRow(
              icon: Icons.calendar_today_outlined,
              label: 'Pickup time',
              value: trip.pickupAt == null
                  ? 'Not available'
                  : DateFormat('dd MMM yyyy, hh:mm a')
                        .format(trip.pickupAt!.toLocal()),
            ),
          ],
        ),

        const SizedBox(height: 28),

        if (!isCompleted && nextStatus != null)
          AppButton(
            label: _actionLabels[trip.status]!,
            onPressed: _isUpdating ? null : () => _updateStatus(trip),
            isLoading: _isUpdating,
          ),

        if (isCompleted)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 12),
                  Expanded(child: Text('This trip has been completed.')),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _TripMap extends StatelessWidget {
  const _TripMap({required this.trip, required this.gpsState});

  final TripResponseModel trip;
  final DriverGpsState gpsState;

  @override
  Widget build(BuildContext context) {
    final pickup = LatLng(trip.pickup.lat, trip.pickup.lng);
    final drop = LatLng(trip.drop.lat, trip.drop.lng);
    final driver = gpsState.latitude == null || gpsState.longitude == null
        ? null
        : LatLng(gpsState.latitude!, gpsState.longitude!);
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: pickup,
        infoWindow: InfoWindow(title: 'Pickup', snippet: trip.pickup.label),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
      Marker(
        markerId: const MarkerId('drop'),
        position: drop,
        infoWindow: InfoWindow(title: 'Drop', snippet: trip.drop.label),
      ),
      if (driver != null)
        Marker(
          markerId: const MarkerId('driver'),
          position: driver,
          infoWindow: const InfoWindow(title: 'Driver'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 260,
        child: GoogleMap(
          initialCameraPosition: CameraPosition(target: pickup, zoom: 13),
          markers: markers,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 4),
                Text(value.isEmpty ? 'Not available' : value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
