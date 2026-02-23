class Edge {
  int to;
  int distance;
  int traffic;
  double fuelRate;

  Edge(this.to, this.distance, this.traffic, this.fuelRate);
}

class Graph {
  int vertices;
  Map<int, List<Edge>> adj = {};

  Graph(this.vertices) {
    for (int i = 0; i < vertices; i++) {
      adj[i] = [];
    }
  }

  void addEdge(int u, int v, int distance) {
    int traffic = (u + v) % 3 + 1; // simulate traffic 1–3
    double fuelRate = 1.2;

    adj[u]!.add(Edge(v, distance, traffic, fuelRate));
    adj[v]!.add(Edge(u, distance, traffic, fuelRate));
  }
}
