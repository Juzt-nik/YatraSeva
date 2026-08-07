import 'dart:math';
import 'package:flutter/material.dart';
//import 'trip_itinerary_details.dart';
import 'models/trip.dart';
import 'trip_storage.dart';
import 'trip_itinerary.dart';

class PlanNewTripPage extends StatefulWidget {
  const PlanNewTripPage({super.key});

  @override
  State<PlanNewTripPage> createState() => _PlanNewTripPageState();
}

class _PlanNewTripPageState extends State<PlanNewTripPage> {
  final TextEditingController startController = TextEditingController();
  final TextEditingController destinationController = TextEditingController();

  final List<Map<String, dynamic>> legs = []; // Stores journey legs

  final List<String> allTransports = [
    "Flight",
    "Cruise",
    "Car",
    "Bike",
    "Walk",
    "Bus",
    "Train",
    "Boat"
  ];

  String? generatedTripId;

  void addCheckpoint() {
    showDialog(
      context: context,
      builder: (context) {
        final TextEditingController checkpointController =
            TextEditingController();

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Add Checkpoint"),
          content: TextField(
            controller: checkpointController,
            decoration: const InputDecoration(
              labelText: "Checkpoint Name",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1976D2),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (checkpointController.text.isNotEmpty) {
                  _insertCheckpoint(checkpointController.text);
                }
                Navigator.pop(context);
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  void _insertCheckpoint(String checkpoint) {
    setState(() {
      if (legs.isEmpty) {
        if (startController.text.isNotEmpty &&
            destinationController.text.isNotEmpty) {
          legs.add({
            "from": startController.text,
            "to": checkpoint,
            "mode": null,
          });
          legs.add({
            "from": checkpoint,
            "to": destinationController.text,
            "mode": null,
          });
        }
      } else {
        var lastLeg = legs.removeLast();
        legs.add({
          "from": lastLeg["from"],
          "to": checkpoint,
          "mode": null,
        });
        legs.add({
          "from": checkpoint,
          "to": lastLeg["to"],
          "mode": null,
        });
      }
    });
  }

  void showSummary() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 6,
                  width: 60,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const Text(
                  "🧳 Trip Summary",
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                ),
                const SizedBox(height: 16),
                ...legs.map((leg) => Card(
                      color: Colors.blue.shade50,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        leading:
                            const Icon(Icons.directions, color: Colors.blue),
                        title: Text("${leg["from"]} → ${leg["to"]}",
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          leg["mode"] == null
                              ? "Mode not selected"
                              : "Mode: ${leg["mode"]}",
                        ),
                      ),
                    )),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.yellow.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    "⚠️ Check the Tourist Spot Safety and plan your trip accordingly",
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

   void confirmTrip() {
    setState(() {
      generatedTripId = "TRIP-${Random().nextInt(999999)}";
    });

    final createdAt = DateTime.now();
  final newTrip = Trip(
    id: generatedTripId!,
    legs: List<Map<String, dynamic>>.from(legs),
    createdAt: createdAt,
  );

  TripStorage().addTrip(newTrip);

  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const TripItineraryPage()),
  );
}
  void cancelTrip() {
    setState(() {
      startController.clear();
      destinationController.clear();
      legs.clear();
      generatedTripId = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("❌ Trip cancelled, all data reset.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Plan New Trip",
          style: TextStyle(
              fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF1976D2), // Indigo
                Color(0xFF64B5F6), // Blue
                Color(0xFFB3E5FC), // Light Blue
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1976D2), // Indigo
              Color(0xFF64B5F6), // Blue
              Color(0xFFB3E5FC), // Light Blue
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                elevation: 10,
                color: Colors.white.withOpacity(0.95),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        "📝 Enter Your Travel Plan",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: startController,
                        decoration: const InputDecoration(
                          labelText: "Starting Point",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: destinationController,
                        decoration: const InputDecoration(
                          labelText: "Destination",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add_location_alt, color: Colors.white),
                        label: const Text("Add Checkpoint", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1976D2),
                          foregroundColor: Colors.white,
                          elevation: 6,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: addCheckpoint,
                      ),
                      const SizedBox(height: 24),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "🚏 Journey Legs:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...legs.map((leg) => Card(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            child: ListTile(
                              leading: const Icon(Icons.route,
                                  color: Colors.orange),
                              title: Text("${leg["from"]} → ${leg["to"]}"),
                              trailing: DropdownButton<String>(
                                hint: const Text("Mode"),
                                value: leg["mode"],
                                items: allTransports
                                    .map((mode) => DropdownMenuItem(
                                        value: mode, child: Text(mode)))
                                    .toList(),
                                onChanged: (val) {
                                  setState(() {
                                    leg["mode"] = val;
                                  });
                                },
                              ),
                            ),
                          )),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D47A1), // Darker blue for contrast
                            foregroundColor: Colors.white,
                            elevation: 6,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: showSummary,
                          child: const Text("Show Summary", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32), // Green for success action
                            foregroundColor: Colors.white,
                            elevation: 6,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: confirmTrip,
                          child: const Text("Confirm Trip Itinerary", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD32F2F), // Red for cancel action
                            foregroundColor: Colors.white,
                            elevation: 6,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: cancelTrip,
                          child: const Text("Cancel Current Trip", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}