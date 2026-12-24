import 'package:driver_booking_app/features/driver/data/models/trip_response_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DriverTripCard extends StatelessWidget {
  const DriverTripCard({
    required this.trip,
    required this.onTap,
    super.key,
  });

  final TripResponseModel trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      trip.reference,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _StatusChip(status: trip.status),
                ],
              ),
              const SizedBox(height: 16),

              Text(
                trip.guestName,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                trip.guestPhone,
                style: theme.textTheme.bodySmall,
              ),

              const Divider(height: 28),

              _LocationRow(
                icon: Icons.trip_origin,
                label: 'Pickup',
                value: trip.pickup.label,
              ),
              const SizedBox(height: 14),
              _LocationRow(
                icon: Icons.location_on_outlined,
                label: 'Drop',
                value: trip.drop.label,
              ),

              const SizedBox(height: 16),

              if (trip.pickupAt != null)
                Text(
                  'Pickup: ${DateFormat('dd MMM yyyy, hh:mm a').format(trip.pickupAt!.toLocal())}',
                  style: theme.textTheme.bodySmall,
                ),

              const SizedBox(height: 12),

              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'View trip details →',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 3),
              Text(
                value.isEmpty ? 'Not available' : value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final label = status
        .split('_')
        .map((word) =>
            word.isEmpty
                ? word
                : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');

    return Chip(
      label: Text(
        label,
        style: const TextStyle(fontSize: 11),
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}