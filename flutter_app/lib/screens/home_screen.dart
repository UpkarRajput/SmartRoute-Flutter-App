import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_app/screens/result_screen.dart';
import 'package:latlong2/latlong.dart';

import '../models/graph.dart';
import '../services/route_service.dart';
import 'location_picker_screen.dart';

enum RoadType { highway, city, mixed }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Selected locations
  LatLng? sourceLatLng;
  LatLng? destinationLatLng;

  String? sourceAddress;
  String? destinationAddress;

  /// Optimization mode
  /// 1 = distance, 2 = time, 3 = fuel
  int selectedMode = 1;

  /// ---------------- CITY WAYPOINTS (ALL INDIA + NE) ----------------
  final List<LatLng> cityCoords = [
    const LatLng(28.6139, 77.2090), // Delhi
    const LatLng(30.7333, 76.7794), // Chandigarh
    const LatLng(26.9124, 75.7873), // Jaipur
    const LatLng(26.8467, 80.9462), // Lucknow
    const LatLng(23.0225, 72.5714), // Ahmedabad
    const LatLng(22.7196, 75.8577), // Indore
    const LatLng(23.2599, 77.4126), // Bhopal
    const LatLng(19.0760, 72.8777), // Mumbai
    const LatLng(18.5204, 73.8567), // Pune
    const LatLng(21.1458, 79.0882), // Nagpur
    const LatLng(17.3850, 78.4867), // Hyderabad
    const LatLng(12.9716, 77.5946), // Bengaluru
    const LatLng(13.0827, 80.2707), // Chennai
    const LatLng(11.0168, 76.9558), // Coimbatore
    const LatLng(9.9312, 76.2673),  // Kochi
    const LatLng(22.5726, 88.3639), // Kolkata
    const LatLng(26.1445, 91.7362), // Guwahati
    const LatLng(23.8315, 91.2868), // Agartala
  ];

  // -------------------- UI --------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Professional off-white background
      appBar: AppBar(
        title: const Text(
          "SmartRoute",
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Where are we heading?",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 1️⃣ THE UNIFIED LOCATION CARD
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          )
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _buildLocationRow(
                            icon: Icons.my_location,
                            iconColor: Colors.blueAccent,
                            hint: "Choose starting point",
                            value: _formatCoords(sourceLatLng),
                            onTap: () => _pickLocation(isSource: true),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 11.5, top: 8, bottom: 8),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                height: 30,
                                width: 2,
                                color: Colors.grey[300],
                              ),
                            ),
                          ),
                          _buildLocationRow(
                            icon: Icons.location_on,
                            iconColor: Colors.redAccent,
                            hint: "Choose destination",
                            value: _formatCoords(destinationLatLng),
                            onTap: () => _pickLocation(isSource: false),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    const Text(
                      "Optimization Mode",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2️⃣ THE PROFESSIONAL MODE SELECTOR CARDS
                    Row(
                      children: [
                        Expanded(
                          child: _buildModeCard(
                            modeValue: 1,
                            title: "Distance",
                            icon: Icons.straighten,
                            activeColor: Colors.blueAccent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildModeCard(
                            modeValue: 2,
                            title: "Time",
                            icon: Icons.flash_on,
                            activeColor: Colors.deepOrangeAccent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildModeCard(
                            modeValue: 3,
                            title: "Eco / Fuel",
                            icon: Icons.eco,
                            activeColor: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 3️⃣ THE FLOATING ACTION BUTTON AREA
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  )
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _findRoute,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black87,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Calculate Route",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------- UI HELPER WIDGETS --------------------

  Widget _buildLocationRow({
    required IconData icon,
    required Color iconColor,
    required String hint,
    required String? value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value != null ? "Selected Location" : hint,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value ?? "Tap map to select",
                  style: TextStyle(
                    fontSize: 16,
                    color: value != null ? Colors.black87 : Colors.grey[400],
                    fontWeight: value != null ? FontWeight.w600 : FontWeight.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.grey[400]),
        ],
      ),
    );
  }

  Widget _buildModeCard({
    required int modeValue,
    required String title,
    required IconData icon,
    required Color activeColor,
  }) {
    final isSelected = selectedMode == modeValue;

    return GestureDetector(
      onTap: () => setState(() => selectedMode = modeValue),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? activeColor : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? activeColor : Colors.grey[500],
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? activeColor : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _formatCoords(LatLng? coords) {
    if (coords == null) return null;
    return "${coords.latitude.toStringAsFixed(4)}, ${coords.longitude.toStringAsFixed(4)}";
  }

  // -------------------- PICK LOCATION & ROUTING LOGIC --------------------
  
  Future<void> _pickLocation({required bool isSource}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LocationPickerScreen()),
    );

    if (result != null) {
      setState(() {
        if (isSource) {
          sourceLatLng = result["latlng"];
          sourceAddress = result["address"];
        } else {
          destinationLatLng = result["latlng"];
          destinationAddress = result["address"];
        }
      });
    }
  }

  void _findRoute() {
    if (sourceLatLng == null || destinationLatLng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please select both a source and destination."),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: Colors.black87,
        ),
      );
      return;
    }

    Graph graph = Graph();

    for (final city in cityCoords) {
      graph.addNode(city);
    }

    void connect(int a, int b, RoadType type) {
      final d = haversine(cityCoords[a], cityCoords[b]);
      double speed;
      double mileage;

      switch (type) {
        case RoadType.highway:
          speed = 100; 
          mileage = 9; 
          break;
        case RoadType.city:
          speed = 30; 
          mileage = 22; 
          break;
        case RoadType.mixed:
          speed = 60; 
          mileage = 15; 
          break;
      }

      final time = d / speed;
      final fuel = d / mileage;
      graph.addEdge(a, b, d, time, fuel);
    }

    // Graph Network
    connect(0, 1, RoadType.highway);
    connect(0, 2, RoadType.highway); 
    connect(0, 3, RoadType.city);    
    connect(1, 2, RoadType.mixed);   
    connect(2, 3, RoadType.mixed);   
    connect(2, 4, RoadType.highway); 
    connect(2, 6, RoadType.mixed);   
    connect(2, 5, RoadType.highway); 
    connect(3, 6, RoadType.city);    
    connect(4, 5, RoadType.city);    
    connect(4, 7, RoadType.highway); 
    connect(5, 6, RoadType.city);    
    connect(5, 7, RoadType.mixed);   
    connect(6, 9, RoadType.mixed);   
    connect(7, 8, RoadType.highway); 
    connect(7, 6, RoadType.mixed);   
    connect(8, 11, RoadType.highway);
    connect(8, 10, RoadType.city);   
    connect(9, 10, RoadType.highway);
    connect(9, 15, RoadType.mixed);  
    connect(3, 15, RoadType.highway);
    connect(10, 11, RoadType.highway);
    connect(10, 12, RoadType.mixed);  
    connect(11, 12, RoadType.highway);
    connect(11, 13, RoadType.city);   
    connect(12, 13, RoadType.mixed);  
    connect(13, 14, RoadType.highway);
    connect(11, 14, RoadType.mixed);  
    connect(15, 16, RoadType.highway);
    connect(16, 17, RoadType.city);   

    int sourceNode = graph.addNode(sourceLatLng!);
    int destinationNode = graph.addNode(destinationLatLng!);

    int nearestSourceCity = findNearestCity(sourceLatLng!);
    int nearestDestCity = findNearestCity(destinationLatLng!);

    final d1 = haversine(sourceLatLng!, cityCoords[nearestSourceCity]);
    final d2 = haversine(destinationLatLng!, cityCoords[nearestDestCity]);

    graph.addEdge(sourceNode, nearestSourceCity, d1, d1 / 50, d1 / 15);
    graph.addEdge(destinationNode, nearestDestCity, d2, d2 / 50, d2 / 15);

    RouteService service = RouteService();
    RouteResult result = service.dijkstra(
      graph,
      sourceNode,
      destinationNode,
      selectedMode,
    );

    final routePoints = result.path.map((i) => graph.nodes[i]).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          routePoints: routePoints,
          distance: result.totalDistance,
          time: result.totalTime,
          fuel: result.totalFuel,
          mode: selectedMode,
        ),
      ),
    );
  }

  int findNearestCity(LatLng point) {
    double minDist = double.infinity;
    int nearestIndex = 0;
    for (int i = 0; i < cityCoords.length; i++) {
      final d = haversine(point, cityCoords[i]);
      if (d < minDist) {
        minDist = d;
        nearestIndex = i;
      }
    }
    return nearestIndex;
  }

  double haversine(LatLng p1, LatLng p2) {
    const double R = 6371;
    final dLat = (p2.latitude - p1.latitude) * pi / 180;
    final dLon = (p2.longitude - p1.longitude) * pi / 180;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(p1.latitude * pi / 180) * cos(p2.latitude * pi / 180) * sin(dLon / 2) * sin(dLon / 2);
    return 2 * R * atan2(sqrt(a), sqrt(1 - a));
  }
}