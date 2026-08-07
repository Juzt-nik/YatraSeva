import 'package:flutter/material.dart';

class HighRiskZoneDetailsPage extends StatelessWidget {
  final Map<String, dynamic> city;
  const HighRiskZoneDetailsPage({super.key, required this.city});

  // Dummy 7-day weather
  List<Map<String, String>> getWeeklyWeather() {
    return [
      {"day": "Mon", "weather": "🌧️ Rainy", "temp": "24°C"},
      {"day": "Tue", "weather": "⛅ Cloudy", "temp": "26°C"},
      {"day": "Wed", "weather": "☀️ Sunny", "temp": "30°C"},
      {"day": "Thu", "weather": "⛈️ Stormy", "temp": "23°C"},
      {"day": "Fri", "weather": "🌤️ Partly Sunny", "temp": "28°C"},
      {"day": "Sat", "weather": "🌧️ Rainy", "temp": "25°C"},
      {"day": "Sun", "weather": "☀️ Sunny", "temp": "31°C"},
    ];
  }

  String getVisitSuggestion() {
    final risk = city["disasterRisk"];
    final tourists = city["touristNumber"];
    final crime = city["crimeRate"];

    if (risk == "Very High" || risk == "Severe") {
      if (tourists > 500000) {
        return "⚠️ Very risky but highly popular. Visit with extreme caution.";
      }
      return "❌ Not Recommended: Very high risk and low tourist activity.";
    } else if (risk == "High") {
      if (crime > 3.0) {
        return "⚠️ Risk present and crime above average. Visit only if necessary.";
      } else {
        return "🟡 Moderate risk. Check weather updates before visiting.";
      }
    } else {
      return "✅ Safe to Visit: Risk is manageable.";
    }
  }

  @override
  Widget build(BuildContext context) {
    final weather = getWeeklyWeather();

    return Scaffold(
      appBar: AppBar(title: Text("${city["name"]} Details")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Info
            Text(city["name"],
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Tourists: ${city["touristNumber"]}"),
            Text("Crime Rate: ${city["crimeRate"]}%"),
            Text("Risk: ${city["disasterRisk"]}",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: city["disasterColor"])),
            const SizedBox(height: 16),

            // Tourist Spots
            const Text("Tourist Spots:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ...city["spots"].map<Widget>((s) => Text("• $s")).toList(),
            const SizedBox(height: 16),

            // Incidents
            const Text("Recent Incidents:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ...city["recentIncidents"].map<Widget>((i) => Text("• $i")).toList(),
            const Divider(height: 30),

            // Weather Forecast
            const Text("7-Day Weather Forecast",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: weather.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final day = weather[i];
                  return Container(
                    width: 100,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.blueAccent),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.blue.shade50,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(day["day"]!,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(day["weather"]!, style: const TextStyle(fontSize: 20)),
                        Text(day["temp"]!),
                      ],
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 30),

            // Suggestion
            const Text("Visit Suggestion:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.yellow.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black26)),
              child: Text(getVisitSuggestion(),
                  style: const TextStyle(fontSize: 16)),
            )
          ],
        ),
      ),
    );
  }
}
