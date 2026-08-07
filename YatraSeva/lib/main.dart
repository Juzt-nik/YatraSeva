import 'package:flutter/material.dart';
import 'package:tourist_app/plan_new_trip.dart';
//import 'package:geolocator/geolocator.dart';

// Import feature files
import 'sign_page.dart';
import 'dashboard_page.dart';
import 'authority_portal.dart';
import 'location_page.dart';
import 'travel_plan_page.dart';
import 'risk_zones_map_page.dart';
import 'tourist_spot.dart';
import 'trip_itinerary.dart';
import 'high_risk_zone_details_page.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tourist App',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const SignPage(),
      routes: {
        '/dashboard': (context) => const DashboardPage(),
        '/authorities': (context) => const AuthoritiesDashboardPage(),
        '/location': (context) => const LocationPage(),
        '/travelplan': (context) => const TravelPage(userId: '', backendUrl: ''),
        '/riskzones': (context) => const RiskZonesMapPage(),
        '/highriskdetails': (context) => HighRiskZoneDetailsPage(city: ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>),
        '/touristspots': (context) => const TouristSpotPage(),
        '/tripitinerary': (context) => const TripItineraryPage(),
        '/plantrip': (context) => const PlanNewTripPage(),
      }
    );
  }
}
