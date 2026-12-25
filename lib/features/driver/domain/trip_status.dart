const Map<String, String> nextTripStatuses = {
  'driver_assigned': 'on_the_way',
  'on_the_way': 'arrived_at_pickup',
  'arrived_at_pickup': 'trip_started',
  'trip_started': 'completed',
};
