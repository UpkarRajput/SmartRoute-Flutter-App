import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatefulWidget {
  final List<LatLng> routePoints;
  final double distance; // km
  final double time;     // hours
  final double fuel;     // liters

  const MapScreen({
    super.key,
    required this.routePoints,
    required this.distance,
    required this.time,
    required this.fuel,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();

    // Auto-fit the full route with controlled zoom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bounds = LatLngBounds.fromPoints(widget.routePoints);
      _mapController.fitBounds(
        bounds,
        options: const FitBoundsOptions(
          padding: EdgeInsets.all(80), // 👈 more context
          maxZoom: 7,                  // 👈 prevent over-zoom
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Route Map"),
      ),
      body: Stack(
        children: [

          /// ---------------- MAP ----------------
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.routePoints.first,
              initialZoom: 5,   // temporary, overridden by fitBounds
              minZoom: 3,
              maxZoom: 18,
            ),
            children: [

              /// TILE LAYER (SAFE PROVIDER)
              TileLayer(
                urlTemplate:
                    "https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png",
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.example.flutter_app',
              ),

              /// ROUTE POLYLINE
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: widget.routePoints,
                    strokeWidth: 5,
                    color: Colors.blue,
                  ),
                ],
              ),

              /// MARKERS
              MarkerLayer(
                markers: _buildMarkers(),
              ),
            ],
          ),

          /// ---------------- ZOOM CONTROLS ----------------
          Positioned(
            right: 16,
            bottom: 120,
            child: Column(
              children: [
                FloatingActionButton(
                  mini: true,
                  heroTag: "zoom_in",
                  onPressed: () {
                    _mapController.move(
                      _mapController.center,
                      _mapController.zoom + 1,
                    );
                  },
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  mini: true,
                  heroTag: "zoom_out",
                  onPressed: () {
                    _mapController.move(
                      _mapController.center,
                      _mapController.zoom - 1,
                    );
                  },
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),

          /// ---------------- METRICS PANEL ----------------
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _metricsPanel(),
          ),
        ],
      ),
    );
  }

  // ---------------- MARKERS ----------------
  List<Marker> _buildMarkers() {
    return [
      Marker(
        point: widget.routePoints.first,
        width: 40,
        height: 40,
        child: const Icon(
          Icons.location_pin,
          color: Colors.green,
          size: 40,
        ),
      ),
      Marker(
        point: widget.routePoints.last,
        width: 40,
        height: 40,
        child: const Icon(
          Icons.flag,
          color: Colors.red,
          size: 30,
        ),
      ),
    ];
  }

  // ---------------- METRICS UI ----------------
  Widget _metricsPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            color: Colors.black.withOpacity(0.2),
          ),
        ],
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [

          _metricItem(
            icon: Icons.route,
            label: "Distance",
            value: "${widget.distance.toStringAsFixed(2)} km",
          ),

          _metricItem(
            icon: Icons.timer,
            label: "Time",
            value: "${(widget.time * 60).toStringAsFixed(1)} min",
          ),

          _metricItem(
            icon: Icons.local_gas_station,
            label: "Fuel",
            value: "${widget.fuel.toStringAsFixed(2)} L",
          ),
        ],
      ),
    );
  }

  Widget _metricItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 28, color: Colors.blue),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}