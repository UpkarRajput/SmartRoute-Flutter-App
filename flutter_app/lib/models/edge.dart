class Edge {
  final int to;
  final double distance; // km
  final double time;     // hours
  final double fuel;    // liters

  Edge({
    required this.to,
    required this.distance,
    required this.time,
    required this.fuel,
  });
}