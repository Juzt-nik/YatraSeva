import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class TripItineraryDetailsPage extends StatefulWidget {
  final String tripId;
  final List<Map<String, dynamic>> legs;
  final DateTime createdAt;

  const TripItineraryDetailsPage({
    super.key,
    required this.tripId,
    required this.legs,
    required this.createdAt,
  });

  @override
  State<TripItineraryDetailsPage> createState() =>
      _TripItineraryDetailsPageState();
}

class _TripItineraryDetailsPageState extends State<TripItineraryDetailsPage> {
  final Map<int, File?> ticketFiles = {};

  Future<void> _pickTicket(int index) async {
    final ImagePicker picker = ImagePicker();
    final XFile? picked =
        await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        ticketFiles[index] = File(picked.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📋 Trip Itinerary Details"),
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text("🆔 Trip ID: ${widget.tripId}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 8),
                    Text("🕒 Created at: ${widget.createdAt}"),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "🧳 Journey Summary",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...widget.legs.asMap().entries.map((entry) {
              int index = entry.key;
              var leg = entry.value;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${leg["from"]} → ${leg["to"]}",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 6),
                      Text(
                        leg["mode"] == null
                            ? "Mode: Not selected"
                            : "Mode: ${leg["mode"]}",
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 10),
                      ticketFiles[index] == null
                          ? TextButton.icon(
                              onPressed: () => _pickTicket(index),
                              icon: const Icon(Icons.upload_file),
                              label: const Text("Upload Ticket"),
                            )
                          : Column(
                              children: [
                                Image.file(ticketFiles[index]!,
                                    height: 120, fit: BoxFit.cover),
                                TextButton.icon(
                                  onPressed: () => _pickTicket(index),
                                  icon: const Icon(Icons.edit),
                                  label: const Text("Replace Ticket"),
                                )
                              ],
                            ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
