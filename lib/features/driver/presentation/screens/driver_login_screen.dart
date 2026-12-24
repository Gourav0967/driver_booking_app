import 'package:driver_booking_app/features/driver/domain/entities/driver_login_request_entity.dart';
import 'package:driver_booking_app/features/driver/presentation/controllers/driver_login_controllers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_button.dart';

class DriverLoginScreen extends ConsumerStatefulWidget {
  const DriverLoginScreen({super.key});

  @override
  ConsumerState<DriverLoginScreen> createState() =>
      _DriverLoginScreenState();
}

class _DriverLoginScreenState extends ConsumerState<DriverLoginScreen> {
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _requestOtp() async {
    final phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your registered phone number')),
      );
      return;
    }

    try {
      final message = await ref
          .read(driverLoginControlller.notifier)
          .requestOtp(DriverLoginRequestEntity(phone: phone));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

      context.push('/verify-otp', extra: phone);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(driverLoginControlller);

    return Scaffold(
      appBar: AppBar(title: const Text('Driver Login')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Text(
                'Welcome, Driver!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text('Enter your registered phone number to continue.'),
              const SizedBox(height: 32),
              AppTextField(
                label: 'Phone Number',
                controller: _phoneController,
                hint: 'Enter registered phone number',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                maxLength: 15,
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Get OTP',
                onPressed: authState.isLoading ? null : _requestOtp,
                isLoading: authState.isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}