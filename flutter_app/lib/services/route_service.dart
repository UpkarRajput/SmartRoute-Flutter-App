import 'package:collection/collection.dart';

import '../models/graph.dart';
import '../models/edge.dart';

class RouteResult {
  final List<int> path;
  final double totalDistance;
  final double totalTime;
  final double totalFuel;

  RouteResult({
    required this.path,
    required this.totalDistance,
    required this.totalTime,
    required this.totalFuel,
  });
}

/// Internal helper for priority queue
class _NodeCost {
  final int node;
  final double cost;

  const _NodeCost(this.node, this.cost);
}

class RouteService {

  /// Dijkstra algorithm
  /// mode: 1 = distance, 2 = time, 3 = fuel
  RouteResult dijkstra(
    Graph graph,
    int source,
    int destination,
    int mode,
  ) {
    final int n = graph.nodes.length;

    final List<double> cost = List.filled(n, double.infinity);
    final List<int> prev = List.filled(n, -1);
    final List<bool> visited = List.filled(n, false);

    /// ✅ Correct and stable priority queue
    final pq = HeapPriorityQueue<_NodeCost>(
      (a, b) => a.cost.compareTo(b.cost),
    );

    cost[source] = 0.0;
    pq.add(const _NodeCost(0, 0)); // temporary, overwritten below
    pq.clear();
    pq.add(_NodeCost(source, 0.0));

    while (pq.isNotEmpty) {
      final current = pq.removeFirst();
      final int u = current.node;

      if (visited[u]) continue;
      visited[u] = true;

      if (u == destination) break;

      for (final Edge e in graph.adjList[u]) {
        final double weight = _edgeWeight(e, mode);
        final double newCost = cost[u] + weight;

        if (newCost < cost[e.to]) {
          cost[e.to] = newCost;
          prev[e.to] = u;
          pq.add(_NodeCost(e.to, newCost));
        }
      }
    }

    /// ❗ No route found
    if (cost[destination] == double.infinity) {
      return RouteResult(
        path: const [],
        totalDistance: 0,
        totalTime: 0,
        totalFuel: 0,
      );
    }

    final List<int> path = _buildPath(prev, destination);

    double totalDistance = 0.0;
    double totalTime = 0.0;
    double totalFuel = 0.0;

    for (int i = 0; i < path.length - 1; i++) {
      final int u = path[i];
      final int v = path[i + 1];

      final Edge edge = graph.adjList[u].firstWhere(
        (e) => e.to == v,
      );

      totalDistance += edge.distance;
      totalTime += edge.time;
      totalFuel += edge.fuel;
    }

    return RouteResult(
      path: path,
      totalDistance: totalDistance,
      totalTime: totalTime,
      totalFuel: totalFuel,
    );
  }

  // ---------------- HELPER METHODS ----------------

  double _edgeWeight(Edge e, int mode) {
    switch (mode) {
      case 1:
        return e.distance; // Shortest Distance
      case 2:
        return e.time;     // Minimum Time
      case 3:
        return e.fuel;     // Minimum Fuel
      default:
        return e.distance;
    }
  }

  List<int> _buildPath(List<int> prev, int dest) {
    final List<int> path = [];
    int current = dest;

    while (current != -1) {
      path.insert(0, current);
      current = prev[current];
    }
    return path;
  }
}