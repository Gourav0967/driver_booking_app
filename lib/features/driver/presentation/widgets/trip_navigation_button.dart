import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/app_button.dart';
import '../../domain/entities/driver_location_entity.dart';

class TripNavigationButton extends StatelessWidget {
  const TripNavigationButton({
    super.key,
    required this.status,
    required this.pickup,
    required this.drop,
    this.openMaps = _launchMaps,
  });

  final String status;
  final DriverLocationEntity pickup;
  final DriverLocationEntity drop;
  final Future<bool> Function(Uri) openMaps;

  static Future<bool> _launchMaps(Uri url) =>
      launchUrl(url, mode: LaunchMode.externalApplication);

  Future<void> _navigate(
    BuildContext context,
    DriverLocationEntity point,
  ) async {
    final url = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${point.lat},${point.lng}',
      'travelmode': 'driving',
      'dir_action': 'navigate',
    });
    try {
      if (await openMaps(url)) return;
    } on Exception {
      // The platform can throw instead of returning false.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Could not open Google Maps. Check that Maps or a browser is installed.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final toPickup = switch (status) {
      'driver_assigned' || 'on_the_way' => true,
      'arrived_at_pickup' || 'trip_started' => false,
      _ => null,
    };
    if (toPickup == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: AppButton(
        label: toPickup ? 'Navigate to pickup' : 'Navigate to drop',
        icon: Icons.navigation_rounded,
        type: AppButtonType.secondary,
        onPressed: () => _navigate(context, toPickup ? pickup : drop),
      ),
    );
  }
}
