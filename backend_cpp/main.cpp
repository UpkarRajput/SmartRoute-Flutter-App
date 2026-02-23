#include "graph.h"

int main() {
    srand(time(0));

    Graph g(6);

    g.addEdge(0,1,10);
    g.addEdge(0,2,15);
    g.addEdge(1,3,12);
    g.addEdge(2,4,10);
    g.addEdge(3,5,2);
    g.addEdge(4,5,5);

    int mode;
    cout << "1. Distance\n2. Time\n3. Fuel\nChoose mode: ";
    cin >> mode;

    g.dijkstra(0,5,mode);

    return 0;
}
