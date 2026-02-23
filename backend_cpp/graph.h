#ifndef GRAPH_H
#define GRAPH_H

#include <bits/stdc++.h>
using namespace std;

struct Edge {
    int to;
    int distance;
    int traffic;
    double fuelRate;
};

class Graph {
private:
    int V;
    vector<vector<Edge>> adj;

public:
    Graph(int vertices);
    void addEdge(int u, int v, int distance);
    void dijkstra(int src, int dest, int mode);
};

#endif
