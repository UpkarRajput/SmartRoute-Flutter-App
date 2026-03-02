import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class ResultScreen extends StatefulWidget {
  final List<LatLng> routePoints;
  final double distance;
  final double time;
  final double fuel;
  final int mode;

  const ResultScreen({
    super.key,
    required this.routePoints,
    required this.distance,
    required this.time,
    required this.fuel,
    required this.mode,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final MapController _mapController = MapController();

  // Dynamic Theming based on the Algorithm's Mode
  Color get _routeColor {
    switch (widget.mode) {
      case 1: return Colors.blueAccent;      // Distance
      case 2: return Colors.deepOrangeAccent;// Time
      case 3: return Colors.teal;            // Fuel (Eco)
      default: return Colors.black;
    }
  }

  String get _modeTitle {
    switch (widget.mode) {
      case 1: return "Shortest Distance";
      case 2: return "Fastest Route";
      case 3: return "Eco-Friendly Route";
      default: return "Optimal Route";
    }
  }

  @override
  void initState() {
    super.initState();
    // Auto-zoom camera to fit the exact route bounds after map loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.routePoints.isNotEmpty) {
        final bounds = LatLngBounds.fromPoints(widget.routePoints);
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.all(50.0),
          ),
        );
      }
    });
  }

  // --- NEW: Zoom logic ---
  void _zoomMap(double zoomDelta) {
    // Note: If you are using an older version of flutter_map, 
    // change `_mapController.camera.zoom` to `_mapController.zoom`
    final currentZoom = _mapController.camera.zoom;
    final currentCenter = _mapController.camera.center;
    _mapController.move(currentCenter, currentZoom + zoomDelta);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeTitle),
        backgroundColor: _routeColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // THE MAP
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.routePoints.first,
              initialZoom: 5.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.smartroute',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: widget.routePoints,
                    strokeWidth: 5.0,
                    color: _routeColor,
                    strokeJoin: StrokeJoin.round,
                    strokeCap: StrokeCap.round,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: widget.routePoints.first,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.location_on, color: Colors.green, size: 40),
                  ),
                  Marker(
                    point: widget.routePoints.last,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                  ),
                ],
              ),
            ],
          ),

          // --- NEW: PROFESSIONAL ZOOM CONTROLS ---
          Positioned(
            right: 20,
            bottom: 160, // Positioned safely above the bottom metrics panel
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    spreadRadius: 2,
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.add, color: Colors.black87),
                    onPressed: () => _zoomMap(1.0),
                    tooltip: "Zoom In",
                  ),
                  Container(
                    height: 1,
                    width: 30,
                    color: Colors.grey.withOpacity(0.2), // Subtle divider
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove, color: Colors.black87),
                    onPressed: () => _zoomMap(-1.0),
                    tooltip: "Zoom Out",
                  ),
                ],
              ),
            ),
          ),

          // THE BOTTOM SHEET METRICS
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 5,
                  )
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MetricColumn(icon: Icons.route, label: "Distance", value: "${widget.distance.toStringAsFixed(1)} km"),
                  _MetricColumn(icon: Icons.timer, label: "Time", value: _formatTime(widget.time)),
                  _MetricColumn(icon: Icons.local_gas_station, label: "Fuel", value: "${widget.fuel.toStringAsFixed(1)} L"),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  // Helper to make hours/minutes look professional
  String _formatTime(double hours) {
    final int h = hours.floor();
    final int m = ((hours - h) * 60).round();
    if (h == 0) return "$m min";
    return "$h hr $m min";
  }
}

class _MetricColumn extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetricColumn({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.grey[700], size: 28),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }
}