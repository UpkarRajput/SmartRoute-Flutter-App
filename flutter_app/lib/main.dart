import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}





// import 'package:flutter/material.dart';
// import 'models/graph.dart';
// import 'services/route_service.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       home: HomeScreen(),
//     );
//   }
// }

// class HomeScreen extends StatelessWidget {
//   const HomeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {

//     Graph graph = Graph(6);
//     graph.addEdge(0,1,10);
//     graph.addEdge(0,2,15);
//     graph.addEdge(1,3,12);
//     graph.addEdge(2,4,10);
//     graph.addEdge(3,5,2);
//     graph.addEdge(4,5,5);

//     RouteService service = RouteService();
//     var result = service.dijkstra(graph, 0, 5, 1);

//     return Scaffold(
//       appBar: AppBar(title: const Text("Smart Route Optimizer")),
//       body: Center(
//         child: Text(
//           "Cost: ${result.cost}\nPath: ${result.path}",
//           textAlign: TextAlign.center,
//           style: const TextStyle(fontSize: 20),
//         ),
//       ),
//     );
//   }
// }
