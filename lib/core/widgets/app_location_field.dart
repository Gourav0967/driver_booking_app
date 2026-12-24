import 'package:flutter/material.dart';

class AppLocationField extends StatelessWidget {
  const AppLocationField({
    required this.label,
    required this.controller,
    required this.icon,
    this.validator,
    super.key,
    this.isEnabled = false,
    this.onTap
  });
  final bool isEnabled;
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final String? Function(String?)? validator;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        TextFormField(
          onTap: onTap,
          controller: controller,
          validator: validator,
          readOnly: !isEnabled,
          decoration: InputDecoration(
            hintText: 'Enter $label',
            prefixIcon: Icon(icon),
            suffixIcon: IconButton(
              onPressed: () {
                // Google Maps location picker will be connected here.
              },
              icon: const Icon(Icons.map_outlined),
            ),
          ),
        ),
      ],
    );
  }
}