import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppDateTimePicker extends StatelessWidget {
  const AppDateTimePicker({
    required this.selectedDateTime,
    required this.onChanged,
    super.key,
  });

  final DateTime selectedDateTime;
  final ValueChanged<DateTime> onChanged;

  Future<void> _selectDateTime(BuildContext context) async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDateTime.isBefore(now)
          ? now
          : selectedDateTime,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );

    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selectedDateTime),
    );

    if (time == null) return;

    onChanged(
      DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _selectDateTime(context),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Pickup date and time',
          prefixIcon: Icon(Icons.calendar_month_outlined),
        ),
        child: Text(
          DateFormat('dd MMM yyyy, hh:mm a')
              .format(selectedDateTime),
        ),
      ),
    );
  }
}