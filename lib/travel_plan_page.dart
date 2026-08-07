import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class TravelPage extends StatefulWidget {
  final String userId;
  // Empty string means "use the local dev server" (see _backendBase below).
  // The old default here was a free ngrok tunnel URL, which expires every
  // time the tunnel restarts -- don't hardcode one of those as a default.
  final String backendUrl;

  const TravelPage({
    super.key,
    required this.userId,
    this.backendUrl = '',
  });

  @override
  State<TravelPage> createState() => _TravelPageState();
}

class _TravelPageState extends State<TravelPage> {
  // Controllers for input fields
  final TextEditingController startController = TextEditingController();
  final TextEditingController destinationController = TextEditingController();
  final List<TextEditingController> checkpointControllers = [];

  // Map and location tracking
  late MapController mapController;
  StreamSubscription<Position>? _positionSub;
  List<GeoPoint> corridorPoints = [];
  List<GeoPoint> routePoints = [];
  final List<GeoPoint> _addedMarkerPoints = [];
  GeoPoint? _userMarkerPoint;
  bool isMapReady = false;
  bool isRouteActive = false;
  String routeStatus = "Ready to Plan Route";

  // Resolves to the local dev server (server/app.py) unless a real
  // backendUrl was explicitly passed in.
  String get _backendBase =>
      widget.backendUrl.isEmpty ? ApiService.devServerBase : widget.backendUrl;

  final List<Map<String, dynamic>> riskZones = [
    {
      'name': 'Barpeta',
      'risk': 'Severe Disaster/Crime',
      'color': Colors.black,
      'point': GeoPoint(latitude: 26.319310, longitude: 91.006941),
    },
    {
      'name': 'Guwahati',
      'risk': 'Very High Organized Crime',
      'color': Colors.red,
      'point': GeoPoint(latitude: 26.115103, longitude: 91.703239),
    },
    {
      'name': 'Kaziranga',
      'risk': 'High Disaster/Crime',
      'color': Colors.orange,
      'point': GeoPoint(latitude: 26.525349, longitude: 92.992416),
    },
    {
      'name': 'Nagaon',
      'risk': 'High Disaster/Crime',
      'color': Colors.orange,
      'point': GeoPoint(latitude: 26.353940, longitude: 92.683770),
    },
    {
      'name': 'Haflong',
      'risk': 'Medium Disaster/Crime',
      'color': Colors.yellow,
      'point': GeoPoint(latitude: 25.164780, longitude: 93.017440),
    },
  ];

  @override
  void initState() {
    super.initState();
    mapController = MapController.customLayer(
      initPosition: GeoPoint(latitude: 26.1445, longitude: 91.7362), // Guwahati, re-centers once user location is found
      customTile: CustomTile(
        sourceName: "opentopomap",
        tileExtension: ".png",
        minZoomLevel: 2,
        maxZoomLevel: 19,
        urlsServers: [
          TileURLs(
            url: "https://tile.opentopomap.org/",
            subdomains: [],
          ),
        ],
        tileSize: 256,
      ),
    );
    _initMap();
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    for (var c in checkpointControllers) {
      c.dispose();
    }
    startController.dispose();
    destinationController.dispose();
    mapController.dispose();
    super.dispose();
  }

  // -------------------- INITIALIZE MAP --------------------
  Future<void> _initMap() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      isMapReady = true;
    });
    
    await _addRiskZones();
    await _initLocationStream();
  }

  // -------------------- LOCATION STREAM --------------------
  Future<void> _initLocationStream() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        log('Location services are disabled.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          log('Location permissions are denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        log('Location permissions are permanently denied');
        return;
      }

      _positionSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).listen(
        (Position position) async {
          final userPoint = GeoPoint(latitude: position.latitude, longitude: position.longitude);
          
          // Update user marker
          await _updateUserMarker(userPoint);
          
          // Send to backend if route is active
          if (isRouteActive) {
            _updateBackend(position.latitude, position.longitude);
          }
        },
        onError: (e) {
          log('Error in position stream: $e');
        },
      );
    } catch (e) {
      log('Error initializing location stream: $e');
    }
  }

  // -------------------- GEOCODING --------------------
  Future<GeoPoint?> _geocodeAddress(String address) async {
    if (address.trim().isEmpty) return null;
    final url = Uri.parse(
        "https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(address)}&format=json&limit=1");

    try {
      final response = await http.get(url, headers: {
        "User-Agent": "Flutter Travel Safety App"
      });

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final lat = double.parse(data[0]["lat"].toString());
          final lon = double.parse(data[0]["lon"].toString());
          return GeoPoint(latitude: lat, longitude: lon);
        }
      }
    } catch (e) {
      log("Geocoding error: $e");
    }
    return null;
  }

  // -------------------- ROUTE PLANNING --------------------
  void _addCheckpointField() {
    setState(() {
      checkpointControllers.add(TextEditingController());
    });
  }

  Future<void> _planSafeRoute() async {
    setState(() {
      routeStatus = "Planning Safe Route...";
    });

    routePoints.clear();

    // Get starting point
    if (startController.text.trim().isNotEmpty) {
      final s = await _geocodeAddress(startController.text);
      if (s != null) routePoints.add(s);
    }

    // Get checkpoints
    for (var ctrl in checkpointControllers) {
      if (ctrl.text.trim().isNotEmpty) {
        final cp = await _geocodeAddress(ctrl.text);
        if (cp != null) routePoints.add(cp);
      }
    }

    // Get destination
    if (destinationController.text.trim().isNotEmpty) {
      final d = await _geocodeAddress(destinationController.text);
      if (d != null) routePoints.add(d);
    }

    if (routePoints.length < 2) {
      _showSnackBar("Please enter at least Start and Destination.", Colors.orange);
      setState(() {
        routeStatus = "Route planning failed";
      });
      return;
    }

    try {
      // Clear previous route
      await _clearPreviousRoute();

      // Add waypoint markers
      for (int i = 0; i < routePoints.length; i++) {
        final point = routePoints[i];
        IconData markerIcon;
        Color markerColor;
        
        if (i == 0) {
          markerIcon = Icons.play_arrow;
          markerColor = Colors.green;
        } else if (i == routePoints.length - 1) {
          markerIcon = Icons.stop;
          markerColor = Colors.red;
        } else {
          markerIcon = Icons.flag;
          markerColor = Colors.blue;
        }

        await mapController.addMarker(
          point,
          markerIcon: MarkerIcon(
            icon: Icon(markerIcon, color: markerColor, size: 40),
          ),
        );
        _addedMarkerPoints.add(point);
      }

      // Send route to backend for safe path calculation
      await _fetchSafeRouteFromBackend();

    } catch (e) {
      setState(() {
        routeStatus = "Route planning error";
      });
      _showSnackBar("Error planning route: $e", Colors.red);
      log("Route planning error: $e");
    }
  }

  Future<void> _fetchSafeRouteFromBackend() async {
    try {
      List<Map<String, double>> waypointsList = routePoints.map((point) => {
        "lat": point.latitude,
        "lon": point.longitude,
      }).toList();

      final response = await http.post(
        Uri.parse("$_backendBase/plan_route/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": widget.userId,
          "waypoints": waypointsList,
          "risk_zones": riskZones.map((zone) => {
            "name": zone["name"],
            "lat": zone["point"].latitude,
            "lon": zone["point"].longitude,
            "risk_level": zone["risk"],
          }).toList(),
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data["safe_route"] != null) {
          List<dynamic> routePts = data["safe_route"];
          corridorPoints = routePts
              .map((p) => GeoPoint(latitude: p["lat"], longitude: p["lon"]))
              .toList();
          
          await _drawSafeCorridor(corridorPoints);
          
          setState(() {
            isRouteActive = true;
            routeStatus = "Safe Route Active - Monitoring...";
          });
          
          _showSnackBar("✅ Safe route calculated successfully!", Colors.green);
          
          // Show route summary
          if (data["route_summary"] != null) {
            _showRouteSummary(data["route_summary"]);
          }
        } else {
          // Fallback: Draw basic route if backend doesn't return safe route
          await _drawBasicRoute();
        }
      } else {
        // Fallback: Draw basic route if backend fails
        await _drawBasicRoute();
        _showSnackBar("Backend unavailable. Showing basic route.", Colors.orange);
      }
    } catch (e) {
      // Fallback: Draw basic route if request fails
      await _drawBasicRoute();
      _showSnackBar("Using offline route planning", Colors.orange);
      log("Backend route fetch error: $e");
    }
  }

  Future<void> _drawBasicRoute() async {
    try {
      final List<GeoPoint> middlePoints = routePoints.length > 2
          ? routePoints.sublist(1, routePoints.length - 1)
          : <GeoPoint>[];

      final RoadInfo info = await mapController.drawRoad(
        routePoints.first,
        routePoints.last,
        roadType: RoadType.car,
        intersectPoint: middlePoints,
        roadOption: const RoadOption(
          roadColor: Colors.blue,
          roadWidth: 6,
          zoomInto: true,
        ),
      );

      setState(() {
        isRouteActive = true;
        routeStatus = "Basic Route Active - Limited Safety Features";
      });

      _showSnackBar("Route: ${info.distance?.toStringAsFixed(2) ?? '-'} km", Colors.blue);
    } catch (e) {
      setState(() {
        routeStatus = "Route drawing failed";
      });
      _showSnackBar("Failed to draw route", Colors.red);
    }
  }

  Future<void> _drawSafeCorridor(List<GeoPoint> points) async {
    if (!isMapReady || points.isEmpty) return;
    
    try {
      await mapController.clearAllRoads();
      
      // Draw safe corridor as connected segments
      for (int i = 0; i < points.length - 1; i++) {
        await mapController.drawRoad(
          points[i],
          points[i + 1],
          roadType: RoadType.car,
          roadOption: const RoadOption(
            roadWidth: 8,
            roadColor: Colors.blueAccent,
            zoomInto: true,
          ),
        );
      }
      
      log('Safe corridor drawn with ${points.length} points');
    } catch (e) {
      log('Error drawing safe corridor: $e');
    }
  }

  // -------------------- BACKEND COMMUNICATION --------------------
  Future<void> _updateBackend(double lat, double lon) async {
    if (!isRouteActive) return;
    
    try {
      final response = await http.post(
        Uri.parse("$_backendBase/update_location/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "lat": lat,
          "lon": lon,
          "user_id": widget.userId,
          "timestamp": DateTime.now().millisecondsSinceEpoch ~/ 1000,
          "route_active": true,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Handle different alert types
        if (data["status"] == "ALERT") {
          String alertType = data["alert_type"] ?? "deviation";
          Color alertColor = Colors.red;
          
          switch (alertType) {
            case "risk_zone":
              alertColor = Colors.black;
              break;
            case "deviation":
              alertColor = Colors.red;
              break;
            case "checkpoint_reached":
              alertColor = Colors.green;
              break;
            case "high_crime_area":
              alertColor = Colors.orange;
              break;
          }
          
          _showSnackBar(data["message"] ?? "⚠️ Route Alert", alertColor);
        }

        // Update route if backend suggests changes
        if (data["updated_route"] != null) {
          List<dynamic> pts = data["updated_route"];
          corridorPoints = pts
              .map((p) => GeoPoint(latitude: p["lat"], longitude: p["lon"]))
              .toList();
          await _drawSafeCorridor(corridorPoints);
        }

        log("✅ Location updated: ${data["message"]}");
      }
    } catch (e) {
      log("Backend communication error: $e");
    }
  }

  // -------------------- USER MARKER --------------------
  Future<void> _updateUserMarker(GeoPoint userPoint) async {
    if (!isMapReady) return;
    
    try {
      // Remove previous user marker
      if (_userMarkerPoint != null) {
        await mapController.removeMarker(_userMarkerPoint!);
      }
      
      // Add new user marker
      _userMarkerPoint = userPoint;
      await mapController.addMarker(
        userPoint,
        markerIcon: const MarkerIcon(
          icon: Icon(Icons.my_location, color: Colors.blue, size: 48),
        ),
      );
    } catch (e) {
      log('Error updating user marker: $e');
    }
  }

  // -------------------- RISK ZONES --------------------
  Future<void> _addRiskZones() async {
    if (!isMapReady) return;
    
    try {
      for (var zone in riskZones) {
        await mapController.addMarker(
          zone['point'],
          markerIcon: MarkerIcon(
            icon: Icon(Icons.warning, color: zone['color'], size: 40),
          ),
        );
      }
      log('Risk zones added successfully');
    } catch (e) {
      log('Error adding risk zones: $e');
    }
  }

  // -------------------- CLEAR FUNCTIONS --------------------
  Future<void> _clearPreviousRoute() async {
    // Clear previous markers
    for (final p in List<GeoPoint>.from(_addedMarkerPoints)) {
      try {
        await mapController.removeMarker(p);
      } catch (_) {}
    }
    _addedMarkerPoints.clear();
    
    // Clear roads
    try {
      await mapController.clearAllRoads();
    } catch (_) {}
  }

  Future<void> _clearMap() async {
    await _clearPreviousRoute();
    routePoints.clear();
    corridorPoints.clear();
    setState(() {
      isRouteActive = false;
      routeStatus = "Ready to Plan Route";
    });
    _showSnackBar("Map cleared", Colors.grey);
  }

  // -------------------- UI HELPERS --------------------
  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showRouteSummary(Map<String, dynamic> summary) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Route Summary"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Distance: ${summary['total_distance']?.toStringAsFixed(2) ?? '-'} km"),
            Text("Estimated Time: ${summary['estimated_time'] ?? '-'}"),
            Text("Risk Level: ${summary['overall_risk'] ?? 'Unknown'}"),
            Text("Safe Checkpoints: ${summary['safe_checkpoints'] ?? 0}"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  // -------------------- LEGEND WIDGET --------------------
  Widget _buildLegend() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, size: 16, color: Colors.blue),
              const SizedBox(width: 6),
              const Text('Risk Levels:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: riskZones.map((zone) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 16, height: 12, color: zone['color']),
                const SizedBox(width: 4),
                Text(zone['name'], style: const TextStyle(fontSize: 11)),
              ],
            )).toList(),
          ),
        ],
      ),
    );
  }

  // -------------------- BUILD UI --------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Travel Safety Tracker"),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Legend
          _buildLegend(),
          
          // Status Bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: isRouteActive ? Colors.green.shade100 : Colors.grey.shade100,
            child: Text(
              routeStatus,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isRouteActive ? Colors.green.shade800 : Colors.grey.shade800,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Form Inputs
          Expanded(
            flex: 1,
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                TextField(
                  controller: startController,
                  decoration: const InputDecoration(
                    labelText: "Starting Point",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.play_arrow, color: Colors.green),
                    hintText: "E.g. Guwahati, Assam",
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: destinationController,
                  decoration: const InputDecoration(
                    labelText: "Destination",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.stop, color: Colors.red),
                    hintText: "E.g. Kaziranga National Park",
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < checkpointControllers.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: checkpointControllers[i],
                      decoration: InputDecoration(
                        labelText: "Checkpoint ${i + 1}",
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.flag, color: Colors.blue),
                        hintText: "Optional waypoint",
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Action Buttons
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _addCheckpointField,
                    icon: const Icon(Icons.add_location_alt),
                    label: const Text("Add Checkpoint"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _planSafeRoute,
                    icon: const Icon(Icons.route),
                    label: const Text("Plan Safe Route"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _clearMap,
                    icon: const Icon(Icons.clear),
                    label: const Text("Clear"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Map
          Expanded(
            flex: 2,
            child: OSMFlutter(
              controller: mapController,
              osmOption: OSMOption(
                userTrackingOption: const UserTrackingOption(
                  enableTracking: true,
                  unFollowUser: false,
                ),
                zoomOption: const ZoomOption(
                  initZoom: 10,
                  minZoomLevel: 5,
                  maxZoomLevel: 19,
                  stepZoom: 1.0,
                ),
                staticPoints: [
                  for (var zone in riskZones)
                    StaticPositionGeoPoint(
                      zone['name'],
                      MarkerIcon(
                        icon: Icon(Icons.warning, color: zone['color'], size: 40),
                      ),
                      [zone['point']],
                    ),
                ],
              ),
              mapIsLoading: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.blue),
                    SizedBox(height: 16),
                    Text("Loading Map...", style: TextStyle(fontSize: 16)),
                  ],
                ),
              ),
              onMapIsReady: (isReady) {
                if (isReady) {
                  setState(() {
                    isMapReady = true;
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}