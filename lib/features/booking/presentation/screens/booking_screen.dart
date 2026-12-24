import 'package:driver_booking_app/features/booking/data/models/bokking_request_model.dart';
import 'package:driver_booking_app/features/booking/presentation/controllers/booking_contrioller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_location_picker/map_location_picker.dart';

import '../../data/models/location_model.dart';

import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_location_field.dart';
import '../../../../core/widgets/app_date_time_picker.dart';
import '../../../../core/widgets/app_error_widget.dart';
import '../../../../core/widgets/app_loading_widget.dart';

import 'package:go_router/go_router.dart';
import '../../domain/entities/booking_response_entity.dart';

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _pickupController = TextEditingController();
  final _dropController = TextEditingController();
  LocationModel? _pickupLocation;
  LocationModel? _dropLocation; 
  DateTime _pickupAt = DateTime.now().add(const Duration(hours: 1));

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _pickupController.dispose();
    _dropController.dispose();
    super.dispose();
  }

  Future<void> _createBooking() async {
    if (!_formKey.currentState!.validate()) return;

    final request = BokkingRequestModel(
      guestName: _nameController.text.trim(),
      guestPhone: _phoneController.text.trim(),
      pickup: _pickupLocation!,
      drop: _dropLocation!,
      pickupAt: _pickupAt,
    );

    await ref.read(bookingControllerProvider.notifier).createBooking(request);
  }

  @override
  Widget build(BuildContext context) {
    final bookingState = ref.watch(bookingControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Book a Driver')),
      body: bookingState.when(
        loading: () => const AppLoadingWidget(),
        error: (error, stackTrace) => AppErrorWidget(
          message: error.toString(),
          onRetry: () {
            ref.read(bookingControllerProvider.notifier).resetBooking();
          },
        ),
        data: (booking) {
          if (booking != null) {
            return _buildSuccess(booking);
          }

          return _buildForm();
        },
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Your journey starts here',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Enter your trip details to find an available driver.'),
            const SizedBox(height: 24),

            AppTextField(
              label: 'Full name',
              hint: 'Enter your name',
              controller: _nameController,
              prefixIcon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name is required';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            AppTextField(
              label: 'Phone number',
              hint: 'Enter your phone number',
              controller: _phoneController,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null ||
                    !RegExp(r'^\+?[0-9]{10,15}$').hasMatch(value.trim())) {
                  return 'Enter a valid phone number';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            AppLocationField(
              label: 'Select Pickup location',
              controller: _pickupController,
              onTap: ()async {
                final res = await chooseLocation(context);
                if(res != null){
                  _pickupController.text = res.label;
                  _pickupLocation = res;
                }
              },
              icon: Icons.trip_origin,
              isEnabled: false,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Pickup location is required';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            AppLocationField(
              label: 'Select Drop location',
              controller: _dropController,
              icon: Icons.location_on_outlined,
              isEnabled: false,
              onTap: ()async {
                final res = await chooseLocation(context);
                if(res != null){
                  _dropController.text = res.label;
                  _dropLocation = res;
                  print("Drop Location Controller: ${_dropController.text}");
                }
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Drop location is required';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            AppDateTimePicker(
              selectedDateTime: _pickupAt,
              onChanged: (dateTime) {
                setState(() {
                  _pickupAt = dateTime;
                });
              },
            ),

            const SizedBox(height: 28),

            AppButton(
              label: 'Confirm Booking',
              icon: Icons.arrow_forward,
              onPressed: _createBooking,
            ),
          ],
        ),
      ),
    );
  }

  Future<LocationModel?> chooseLocation(BuildContext context) async {
  final PickedPlace? picked = await showMapLocationPicker(
    context,
    config: MapLocationPickerConfig(
      // Avoid hardcoding keys directly in source code when possible
      apiKey: const String.fromEnvironment('MAPS_API_KEY'),
      onError: (MapLocationPickerException e) {
        debugPrint('${e.kind}: ${e.message}');
      },
    ),
  );

  // Guard against using context if the widget unmounted while awaiting
  if (!context.mounted || picked == null) {
    return null;
  }

  return LocationModel(
    // displayLabel is guaranteed non-null if formattedAddress is null
    label: picked.formattedAddress ?? picked.displayLabel,
    lat: picked.latLng.latitude,
    lng: picked.latLng.longitude,
  );
}


  Widget _buildSuccess(BookingResponseEntity booking) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 60),
          const SizedBox(height: 16),
          const Text(
            'Booking confirmed!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Text('Reference: ${booking.bookingReference}'),
          Text('Status: ${booking.status}'),
          const Divider(height: 30),
          const Text(
            'Assigned Driver',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text('Name: ${booking.driver.name}'),
          Text('Phone: ${booking.driver.phone}'),
          Text('Vehicle: ${booking.driver.vehicleNumber}'),
          const SizedBox(height: 20),
          const Text('Tracking token'),
          SelectableText(booking.trackingToken),
          const SizedBox(height: 20),
          AppButton(
            label: 'Track my driver',
            icon: Icons.my_location,
            onPressed: () => context.push('/track', extra: booking.trackingToken),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Create Another Booking',
            type: AppButtonType.secondary,
            onPressed: () {
              ref.read(bookingControllerProvider.notifier).resetBooking();
            },
          ),
        ],
      ),
    );
  }
}
