import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../data/tracking_repository.dart';

typedef TrackingState = ({TrackingSnapshot? trip, String? message});

final trackingRepositoryProvider = Provider(
  (ref) => TrackingRepository(ref.watch(dioProvider)),
);

final trackingProvider = StreamProvider.autoDispose
    .family<TrackingState, String>((ref, token) {
      final repository = ref.watch(trackingRepositoryProvider);
      final cancel = CancelToken();
      final updates = StreamController<TrackingState>();
      Timer? timer;
      TrackingSnapshot? last;
      ref.onDispose(() {
        timer?.cancel();
        cancel.cancel();
        updates.close();
      });

      Future<void> refresh() async {
        try {
          final trip = await repository.fetch(token, cancel);
          if (cancel.isCancelled) return;
          last = trip;
          updates.add((trip: trip, message: null));
          if (trip.status == 'completed') return;
        } catch (error) {
          if (cancel.isCancelled) return;
          if (error is DioException &&
              [404, 422].contains(error.response?.statusCode)) {
            updates.add((
              trip: null,
              message: 'Booking not found. Check your tracking token.',
            ));
            return;
          }
          updates.add((
            trip: last,
            message: 'Unable to refresh tracking. Retrying shortly.',
          ));
        }
        timer = Timer(const Duration(seconds: 7), refresh);
      }

      refresh();
      return updates.stream;
    });
