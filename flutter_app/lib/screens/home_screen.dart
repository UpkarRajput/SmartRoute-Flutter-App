import 'package:flutter/material.dart';
import '../models/graph.dart';
import '../services/route_service.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  int? selectedSource;
  int? selectedDestination;
  int selectedMode = 1;

  final List<String> cities = [
    "Delhi",
    "Chandigarh",
    "Jaipur",
    "Lucknow",
    "Amritsar",
    "Agra"
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Route Optimizer"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            /// SOURCE DROPDOWN
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(labelText: "Select Source"),
              value: selectedSource,
              items: List.generate(
                cities.length,
                (index) => DropdownMenuItem(
                  value: index,
                  child: Text(cities[index]),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  selectedSource = value;
                });
              },
            ),

            const SizedBox(height: 20),

            /// DESTINATION DROPDOWN
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(labelText: "Select Destination"),
              value: selectedDestination,
              items: List.generate(
                cities.length,
                (index) => DropdownMenuItem(
                  value: index,
                  child: Text(cities[index]),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  selectedDestination = value;
                });
              },
            ),

            const SizedBox(height: 30),

            /// MODE SELECTION
            const Text("Optimization Mode", style: TextStyle(fontSize: 18)),

            RadioListTile(
              title: const Text("Shortest Distance"),
              value: 1,
              groupValue: selectedMode,
              onChanged: (value) {
                setState(() {
                  selectedMode = value!;
                });
              },
            ),

            RadioListTile(
              title: const Text("Minimum Time"),
              value: 2,
              groupValue: selectedMode,
              onChanged: (value) {
                setState(() {
                  selectedMode = value!;
                });
              },
            ),

            RadioListTile(
              title: const Text("Minimum Fuel"),
              value: 3,
              groupValue: selectedMode,
              onChanged: (value) {
                setState(() {
                  selectedMode = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            /// 🔄 REFRESH TRAFFIC BUTTON
            ElevatedButton(
              onPressed: () {
                setState(() {
                  // Rebuilds widget → traffic weights regenerate
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Traffic conditions refreshed!"),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Refresh Traffic"),
            ),

            const SizedBox(height: 15),

            /// 🚀 FIND ROUTE BUTTON
            ElevatedButton(
              onPressed: () {
                if (selectedSource == null || selectedDestination == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please select both cities")),
                  );
                  return;
                }

                Graph graph = Graph(6);
                graph.addEdge(0,1,10);
                graph.addEdge(0,2,15);
                graph.addEdge(1,3,12);
                graph.addEdge(2,4,10);
                graph.addEdge(3,5,2);
                graph.addEdge(4,5,5);

                RouteService service = RouteService();
                var result = service.dijkstra(
                    graph,
                    selectedSource!,
                    selectedDestination!,
                    selectedMode
                );

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ResultScreen(result: result),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Find Route"),
            )
          ],
        ),
      ),
    );
  }
}
