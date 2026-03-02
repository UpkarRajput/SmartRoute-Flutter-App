import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  /// 🇮🇳 India center
  static const LatLng indiaCenter = LatLng(22.9734, 78.6569);

  LatLng? _selectedPoint;
  String? _selectedAddress;

  // Autocomplete variables
  Timer? _debounce;
  List<dynamic> _suggestions = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // ------------------ LIVE AUTOCOMPLETE SEARCH ------------------
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (query.trim().length < 3) {
      setState(() => _suggestions = []);
      return;
    }

    setState(() => _isLoading = true);

    // Wait 500ms after the user stops typing to avoid spamming the API
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _fetchSuggestions(query);
    });
  }

  Future<void> _fetchSuggestions(String query) async {
    // Added countrycodes=in to highly prioritize Indian locations
    final url = Uri.parse(
      "https://nominatim.openstreetmap.org/search"
      "?q=$query&format=json&limit=5&countrycodes=in",
    );

    try {
      final response = await http.get(
        url,
        headers: {"User-Agent": "SmartRouteApp/1.0"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _suggestions = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // ------------------ SELECTING A LOCATION ------------------
  void _selectLocation(double lat, double lon, String address) {
    final point = LatLng(lat, lon);
    
    setState(() {
      _selectedPoint = point;
      _selectedAddress = address;
      _suggestions = []; // Clear suggestions
      _searchController.text = address.split(',').first; // Clean up search bar
    });

    _searchFocusNode.unfocus(); // Close keyboard
    _mapController.move(point, 14.0); // Smooth zoom to location
  }

  void _confirmLocation() {
    if (_selectedPoint != null) {
      Navigator.pop(context, {
        "latlng": _selectedPoint,
        "address": _selectedAddress ?? "Selected location",
      });
    }
  }

  // ------------------ UI ------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// 1️⃣ FULL SCREEN MAP
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: indiaCenter,
              initialZoom: 5,
              minZoom: 3,
              maxZoom: 18,
              onTap: (tapPosition, point) {
                _searchFocusNode.unfocus();
                setState(() {
                  _suggestions = [];
                  _selectedPoint = point;
                  _selectedAddress = "Lat: ${point.latitude.toStringAsFixed(4)}, Lng: ${point.longitude.toStringAsFixed(4)}";
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate: "https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png",
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.example.flutter_app',
              ),
              if (_selectedPoint != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedPoint!,
                      width: 50,
                      height: 50,
                      alignment: Alignment.topCenter, // Anchors pin to the exact spot
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.black87,
                        size: 50,
                      ),
                    ),
                  ],
                ),
            ],
          ),

          /// 2️⃣ FLOATING SEARCH BAR & BACK BUTTON
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Beautiful floating back button
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 3)),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.black87),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      
                      // Floating Search Input
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 3)),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            onChanged: _onSearchChanged,
                            decoration: InputDecoration(
                              hintText: "Search for a city...",
                              hintStyle: TextStyle(color: Colors.grey[400]),
                              prefixIcon: const Icon(Icons.search, color: Colors.grey),
                              suffixIcon: _isLoading 
                                ? const Padding(
                                    padding: EdgeInsets.all(12.0),
                                    child: SizedBox(
                                      width: 20, height: 20, 
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)
                                    ),
                                  )
                                : IconButton(
                                    icon: const Icon(Icons.clear, color: Colors.grey),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _suggestions = []);
                                    },
                                  ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  /// 3️⃣ AUTOCOMPLETE DROPDOWN SUGGESTIONS
                  if (_suggestions.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(left: 60), // Align with search bar
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5)),
                        ],
                      ),
                      constraints: const BoxConstraints(maxHeight: 250),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: _suggestions.length,
                        separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey[200]),
                        itemBuilder: (context, index) {
                          final item = _suggestions[index];
                          final nameParts = item['display_name'].toString().split(',');
                          final mainName = nameParts.first;
                          final subName = nameParts.length > 1 ? nameParts.sublist(1).join(',').trim() : '';

                          return ListTile(
                            leading: const Icon(Icons.location_on_outlined, color: Colors.grey),
                            title: Text(mainName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(subName, maxLines: 1, overflow: TextOverflow.ellipsis),
                            onTap: () {
                              _selectLocation(
                                double.parse(item['lat']),
                                double.parse(item['lon']),
                                item['display_name'],
                              );
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),

          /// 4️⃣ FLOATING "CONFIRM" BUTTON AT BOTTOM
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            bottom: _selectedPoint != null ? 40 : -100, // Slides up when point is selected
            left: 20,
            right: 20,
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 5)),
                ]
              ),
              child: ElevatedButton(
                onPressed: _confirmLocation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black87,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text(
                  "Confirm Location",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}