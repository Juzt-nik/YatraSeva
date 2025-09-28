import 'package:flutter/material.dart';
import 'trip_storage.dart';
import 'trip_itinerary_details.dart';
import 'models/trip.dart';

class TripItineraryPage extends StatelessWidget {
  const TripItineraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final trips = TripStorage().trips;

    return Scaffold(
      appBar: AppBar(
        title: const Text("🧾 My Trips"),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1976D2), Color(0xFF64B5F6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: trips.isEmpty
          ? const Center(
              child: Text("No trips yet. Plan a new trip!"),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: trips.length,
              itemBuilder: (context, index) {
                final Trip trip = trips[index];
                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: const Icon(Icons.flight_takeoff,
                        color: Colors.blue),
                    title: Text("Trip ID: ${trip.id}"),
                    subtitle: Text(
                        "Created: ${trip.createdAt.toLocal().toString().split('.')[0]}"),
                    trailing: const Icon(Icons.arrow_forward_ios,
                        color: Colors.grey),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TripItineraryDetailsPage(
                            tripId: trip.id,
                            legs: trip.legs,
                            createdAt: trip.createdAt,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
