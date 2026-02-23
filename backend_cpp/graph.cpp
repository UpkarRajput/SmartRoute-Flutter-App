#include "graph.h"

Graph::Graph(int vertices) {
    V = vertices;
    adj.resize(V);
}

void Graph::addEdge(int u, int v, int distance) {
    int traffic = rand() % 3 + 1;   // simulate traffic (1-3)
    double fuelRate = 1.2;          // constant fuel rate

    adj[u].push_back({v, distance, traffic, fuelRate});
    adj[v].push_back({u, distance, traffic, fuelRate});
}

void Graph::dijkstra(int src, int dest, int mode) {

    vector<double> dist(V, 1e9);
    vector<int> parent(V, -1);

    priority_queue<pair<double,int>,
        vector<pair<double,int>>,
        greater<pair<double,int>>> pq;

    dist[src] = 0;
    pq.push({0, src});

    while(!pq.empty()) {
        int u = pq.top().second;
        pq.pop();

        for(auto edge : adj[u]) {
            double weight;

            if(mode == 1)
                weight = edge.distance;
            else if(mode == 2)
                weight = edge.distance * edge.traffic;
            else
                weight = edge.distance * edge.fuelRate;

            if(dist[u] + weight < dist[edge.to]) {
                dist[edge.to] = dist[u] + weight;
                parent[edge.to] = u;
                pq.push({dist[edge.to], edge.to});
            }
        }
    }

    cout << "\nOptimal Cost: " << dist[dest] << endl;

    vector<int> path;
    for(int v = dest; v != -1; v = parent[v])
        path.push_back(v);

    reverse(path.begin(), path.end());

    cout << "Path: ";
    for(int node : path)
        cout << node << " ";
    cout << endl;
}
