import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_button.dart';
import '../../booking/domain/entities/location_entity.dart';
import '../data/tracking_repository.dart';
import 'tracking_controller.dart';

class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({super.key, this.initialToken});
  final String? initialToken;
  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  late String token = widget.initialToken?.trim() ?? '';
  final form = GlobalKey<FormState>();

  void submit() {
    if (form.currentState!.validate()) {
      setState(() => form.currentState!.save());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Track booking'),
      actions: [
        if (token.isNotEmpty)
          TextButton(
            onPressed: () => setState(() => token = ''),
            child: const Text('Change token'),
          ),
      ],
    ),
    body: token.isEmpty
        ? SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: form,
              child: Column(
                children: [
                  const Text(
                    'Enter the tracking token from your booking confirmation.',
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Tracking token',
                      border: OutlineInputBorder(),
                    ),
                    autocorrect: false,
                    enableSuggestions: false,
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Enter a tracking token'
                        : null,
                    onSaved: (value) => token = value!.trim(),
                    onFieldSubmitted: (_) => submit(),
                  ),
                  const SizedBox(height: 20),
                  AppButton(label: 'Track my driver', onPressed: submit),
                ],
              ),
            ),
          )
        : ref
              .watch(trackingProvider(token))
              .when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) =>
                    const Center(child: Text('Unable to load tracking.')),
                data: (state) => ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (state.message case final message?)
                      ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: Text(message),
                        trailing: IconButton(
                          tooltip: 'Retry',
                          icon: const Icon(Icons.refresh),
                          onPressed: () =>
                              ref.invalidate(trackingProvider(token)),
                        ),
                      ),
                    if (state.trip case final trip?) _TripView(trip),
                  ],
                ),
              ),
  );
}

class _TripView extends StatelessWidget {
  const _TripView(this.trip);
  final TrackingSnapshot trip;

  @override
  Widget build(BuildContext context) {
    final done = trip.status == 'completed';
    final time = trip.recordedAt;
    final status = trip.status.replaceAll('_', ' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Booking ${trip.reference}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(done ? Icons.check_circle : Icons.directions_car),
          title: Text(
            toBeginningOfSentenceCase(status),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          subtitle: Text(
            time != null
                ? 'Last location update: ${DateFormat('d MMM, h:mm:ss a').format(time)}'
                : done
                ? 'No location updates recorded'
                : 'Waiting for the driver’s first location',
          ),
        ),
        SizedBox(
          height: 320,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: _TripMap(trip),
          ),
        ),
        if (trip.driver case final driver?)
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(driver.name),
              subtitle: Text('${driver.phone}  •  ${driver.vehicleNumber}'),
            ),
          ),
        ListTile(
          leading: const Icon(Icons.trip_origin),
          title: const Text('Pickup'),
          subtitle: Text(trip.pickup.label),
        ),
        ListTile(
          leading: const Icon(Icons.location_on_outlined),
          title: const Text('Drop'),
          subtitle: Text(trip.drop.label),
        ),
      ],
    );
  }
}

class _TripMap extends StatefulWidget {
  const _TripMap(this.trip);
  final TrackingSnapshot trip;
  @override
  State<_TripMap> createState() => _TripMapState();
}

class _TripMapState extends State<_TripMap> {
  GoogleMapController? controller;
  LatLng point(LocationEntity location) => LatLng(location.lat, location.lng);

  @override
  void didUpdateWidget(_TripMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final position = widget.trip.position;
    final previous = oldWidget.trip.position;
    if (position != null &&
        (previous == null || point(previous) != point(position))) {
      controller?.animateCamera(CameraUpdate.newLatLng(point(position)));
    }
  }

  Marker marker(String name, LocationEntity location, double hue) => Marker(
    markerId: MarkerId(name),
    position: point(location),
    infoWindow: InfoWindow(title: name, snippet: location.label),
    icon: BitmapDescriptor.defaultMarkerWithHue(hue),
  );

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: point(trip.position ?? trip.pickup),
        zoom: 15,
      ),
      onMapCreated: (map) => controller = map,
      markers: {
        marker('Pickup', trip.pickup, BitmapDescriptor.hueGreen),
        marker('Drop', trip.drop, BitmapDescriptor.hueRed),
        if (trip.position case final position?)
          marker('Driver', position, BitmapDescriptor.hueBlue),
      },
    );
  }
}
