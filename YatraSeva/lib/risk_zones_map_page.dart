import 'package:flutter/material.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'api_service.dart';

class RiskZonesMapPage extends StatefulWidget {
  const RiskZonesMapPage({Key? key}) : super(key: key);

  @override
  State<RiskZonesMapPage> createState() => _RiskZonesMapPageState();
}

class _RiskZonesMapPageState extends State<RiskZonesMapPage> {
  late final MapController mapController;

  // Define sample zones; use real polygon points for production!
  final List<Map<String, dynamic>> riskZones = [
    {
      'name': 'Barpeta',
      'risk': 'Severe Disaster/Crime',
      'color': Colors.black,
      'polygon': [
        GeoPoint(latitude: 26.254650, longitude: 90.592300),
        GeoPoint(latitude: 26.263000	, longitude: 90.714100),
        GeoPoint(latitude: 26.220030, longitude: 90.998340),
        GeoPoint(latitude: 26.376234, longitude: 91.110293),
      ],
      'point': [
         GeoPoint(latitude: 26.319310, longitude: 91.006941),
      ],
    },
    // Add more zones...
    {
      'name': 'Guwahati',
      'risk': 'VeryHigh Organized Crime',
      'color': Colors.red,
      'point': [
        GeoPoint(latitude: 26.115103, longitude: 91.703239),
      ],
    },

    {
      'name': 'Kaziranga',
      'risk': 'High Disaster/Crime',
      'color': Colors.orange,
      'point': [
        GeoPoint(latitude: 26.525349, longitude: 92.992416),
      ],
    },

    {
      'name': 'Nagaon',
      'risk': 'High Disaster/Crime',
      'color': Colors.orange,
      'point': [
        GeoPoint(latitude: 26.353940, longitude: 92.683770),
      ],
    },

    
    {
      'name': 'Haflong',
      'risk': 'High Disaster/Crime',
      'color': Colors.yellow,
      'point': [
        GeoPoint(latitude: 25.164780, longitude: 93.017440),
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    mapController = MapController.customLayer(
      initPosition: GeoPoint(latitude: 26.1445, longitude: 91.7362), // Guwahati, center of the Assam risk zones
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
  }

  Widget _buildLegend() {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, // align left
      children: [
        _legendItem(Colors.black, 'Severe Disaster/Crime'),
        SizedBox(height: 6),
        _legendItem(Colors.red, 'Very High Organized Crime'),
        SizedBox(height: 6),
        _legendItem(Colors.orange, 'High Disaster/Crime'),
        SizedBox(height: 6),
        _legendItem(Colors.yellow, 'Medium Disaster/Crime'),
        // Add more for other risk types...
      ],
    ),
  );
}

  Widget _legendItem(Color color, String label) {
    return Row(children: [
      Container(width: 20, height: 14, color: color),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 13)),
      const SizedBox(width: 14),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Assam High-Risk Zones")),
      body: Column(
        children: [
          _buildLegend(),
          Expanded(
            child: OSMFlutter(
              controller: mapController,
              osmOption: OSMOption(
                userTrackingOption: const UserTrackingOption(
                  enableTracking: true,
                  unFollowUser: false,
                ),
                zoomOption: const ZoomOption(
                  initZoom: 7,
                  minZoomLevel: 5,
                  maxZoomLevel: 18,
                ),
               staticPoints: [
  for (var zone in riskZones)
    StaticPositionGeoPoint(
      zone['name'],
      MarkerIcon(
        icon: Icon(Icons.warning,
            color: zone['color'], size: 40),
      ),
      (zone['polygon'] ?? zone['point']) as List<GeoPoint>,
    ),
],
              ),
              // polygonOption removed: OSMFlutter does not support this parameter.
            ),
          ),
        ],
      ),
    );
  }
  void _fetchPrediction() async {
  try {
    final result = await ApiService.getPrediction({
      "feature1": 42,
      "feature2": "example"
    });
    print(result); // handle it in UI
  } catch (e) {
    print("Error: $e");
  }
}


}
