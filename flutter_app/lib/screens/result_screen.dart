import 'package:flutter/material.dart';
import '../services/route_service.dart';

class ResultScreen extends StatelessWidget {

  final RouteResult result;

  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Route Result")),
body: Padding(
  padding: const EdgeInsets.all(20),
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Icon(Icons.route, size: 80, color: Colors.blue),
      const SizedBox(height: 20),
      Text(
        "Optimal Cost: ${result.cost.toStringAsFixed(2)}",
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 20),
      Text(
        "Path: ${result.path.join(" → ")}",
        style: const TextStyle(fontSize: 20),
      ),
    ],
  ),
),
    );
  }
}
