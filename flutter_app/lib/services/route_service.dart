import 'package:collection/collection.dart';
import '../models/graph.dart';

class RouteResult {
  double cost;
  List<int> path;

  RouteResult(this.cost, this.path);
}

class RouteService {

  RouteResult dijkstra(Graph graph, int src, int dest, int mode) {
    int V = graph.vertices;
    List<double> dist = List.filled(V, double.infinity);
    List<int> parent = List.filled(V, -1);

    var pq = HeapPriorityQueue<MapEntry<double, int>>(
      (a, b) => a.key.compareTo(b.key),
    );

    dist[src] = 0;
    pq.add(MapEntry(0, src));

    while (pq.isNotEmpty) {
      var current = pq.removeFirst();
      int u = current.value;

      for (var edge in graph.adj[u]!) {
        double weight;

        if (mode == 1) {
          weight = edge.distance.toDouble();
        } else if (mode == 2) {
          weight = edge.distance * edge.traffic.toDouble();
        } else {
          weight = edge.distance * edge.fuelRate;
        }

        if (dist[u] + weight < dist[edge.to]) {
          dist[edge.to] = dist[u] + weight;
          parent[edge.to] = u;
          pq.add(MapEntry(dist[edge.to], edge.to));
        }
      }
    }

    List<int> path = [];
    for (int v = dest; v != -1; v = parent[v]) {
      path.insert(0, v);
    }

    return RouteResult(dist[dest], path);
  }
}
