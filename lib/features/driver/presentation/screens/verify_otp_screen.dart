import 'package:driver_booking_app/features/driver/domain/entities/driver_verify_otp_entity.dart';
import 'package:driver_booking_app/features/driver/presentation/controllers/driver_login_controllers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_button.dart';

class DriverOtpScreen extends ConsumerStatefulWidget {
  const DriverOtpScreen({
    required this.phone,
    super.key,
  });

  final String phone;

  @override
  ConsumerState<DriverOtpScreen> createState() =>
      _DriverOtpScreenState();
}

class _DriverOtpScreenState extends ConsumerState<DriverOtpScreen> {
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();

    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the 6-digit OTP')),
      );
      return;
    }

    try {
      final driver = await ref
          .read(driverLoginControlller.notifier)
          .verifyOtp(
           DriverVerifyOtpEntity(otp: otp, phone: widget.phone)
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Welcome ${driver.driverName}')),
      );

      context.go('/driver-dashboard');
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
      appBar: AppBar(title: const Text('Verify OTP')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Text(
                'OTP Verification',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text('Enter the OTP sent to ${widget.phone}'),
              const SizedBox(height: 32),
              AppTextField(
                label: 'OTP',
                controller: _otpController,
                hint: 'Enter 6-digit OTP',
                prefixIcon: Icons.lock_outline,
                keyboardType: TextInputType.number,
                maxLength: 6,
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Verify & Login',
                onPressed: authState.isLoading ? null : _verifyOtp,
                isLoading: authState.isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}