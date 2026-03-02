import 'dart:math';
import 'package:latlong2/latlong.dart';
import 'edge.dart';

class Graph {
  final List<LatLng> nodes = [];
  final List<List<Edge>> adjList = [];

  final Random _random = Random();

  // ---------------- ADD NODE ----------------
  int addNode(LatLng point) {
    nodes.add(point);
    adjList.add([]);
    return nodes.length - 1;
  }

  // ---------------- ADD EDGE ----------------
  void addEdge(
    int from,
    int to,
    double distance,
    double time,
    double fuel,
  ) {
    // prevent duplicate edges
    if (adjList[from].any((e) => e.to == to)) return;

    adjList[from].add(
      Edge(to: to, distance: distance, time: time, fuel: fuel),
    );
    adjList[to].add(
      Edge(to: from, distance: distance, time: time, fuel: fuel),
    );
  }

  // ---------------- INTERMEDIATE NODES ----------------
  void addIntermediateNodes(
    LatLng source,
    LatLng destination, {
    int count = 6,
  }) {
    for (int i = 1; i <= count; i++) {
      double t = i / (count + 1);

      double lat =
          source.latitude + (destination.latitude - source.latitude) * t;
      double lng =
          source.longitude + (destination.longitude - source.longitude) * t;

      // small random deviation (realistic roads)
      lat += (_random.nextDouble() - 0.5) * 0.02;
      lng += (_random.nextDouble() - 0.5) * 0.02;

      addNode(LatLng(lat, lng));
    }
  }

  // ---------------- AUTO CONNECT (FIXED) ----------------
  void autoConnect({
    int neighbors = 3,
    double avgSpeed = 50, // km/h
    double mileage = 15,  // km/l
  }) {
    for (int i = 0; i < nodes.length; i++) {
      List<MapEntry<int, double>> distances = [];

      for (int j = 0; j < nodes.length; j++) {
        if (i == j) continue;
        double d = _haversine(nodes[i], nodes[j]);
        distances.add(MapEntry(j, d));
      }

      distances.sort((a, b) => a.value.compareTo(b.value));

      for (int k = 0; k < min(neighbors, distances.length); k++) {
        int to = distances[k].key;
        double dist = distances[k].value;

        // --------- KEY FIX: BREAK PROPORTIONALITY ---------

        // road condition simulation
        double speedFactor = 0.6 + _random.nextDouble() * 0.8;   // 0.6 – 1.4
        double mileageFactor = 0.7 + _random.nextDouble() * 0.6; // 0.7 – 1.3

        double actualSpeed = avgSpeed * speedFactor;
        double actualMileage = mileage * mileageFactor;

        double time = dist / actualSpeed;
        double fuel = dist / actualMileage;

        addEdge(i, to, dist, time, fuel);
      }
    }
  }

  // ---------------- HAVERSINE ----------------
  double _haversine(LatLng p1, LatLng p2) {
    const R = 6371; // Earth radius in km
    double dLat = _deg2rad(p2.latitude - p1.latitude);
    double dLon = _deg2rad(p2.longitude - p1.longitude);

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(p1.latitude)) *
            cos(_deg2rad(p2.latitude)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _deg2rad(double deg) => deg * pi / 180;
}