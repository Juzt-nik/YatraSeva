import 'package:flutter/material.dart';

class HighRiskZoneDetailsPage extends StatelessWidget {
  final Map<String, dynamic> city;

  const HighRiskZoneDetailsPage({Key? key, required this.city})
      : super(key: key);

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
    final weeklyWeather = getWeeklyWeather();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          city["name"],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.fromARGB(255, 23, 101, 179),
                Color.fromARGB(255, 52, 129, 206),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1976D2), // Indigo/Blue
              Color(0xFF64B5F6), // Blue
              Color(0xFFB3E5FC), // Light Blue
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            color: Colors.white.withOpacity(0.95),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 10,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // City name + risk circle
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: city["disasterColor"],
                        child: Text(
                          city["disasterRisk"],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          city["name"],
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Info box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: Colors.blue.shade200,
                        width: 1.3,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("👥 Tourists: ${city["touristNumber"]}",
                            style: const TextStyle(fontSize: 16)),
                        Text("🚨 Crime Rate: ${city["crimeRate"]}%",
                            style: const TextStyle(fontSize: 16)),
                        Text("⚡ Risk Level: ${city["disasterRisk"]}",
                            style: const TextStyle(fontSize: 16)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 7-Day Weather Report
                  const Text(
                    "🌤️ 7-Day Weather Forecast:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.lightBlue.shade50,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: Colors.lightBlue.shade200,
                        width: 1.3,
                      ),
                    ),
                    child: Column(
                      children: weeklyWeather.map((weather) => 
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width: 40,
                                child: Text(
                                  weather["day"]!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    weather["weather"]!,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              ),
                              Text(
                                weather["temp"]!,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue,
                                ),
                              ),
                            ],
                          ),
                        )
                      ).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Tourist Spots
                  const Text(
                    "📍 Tourist Spots:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...city["spots"].map<Widget>(
                    (spot) => ListTile(
                      leading: const Icon(Icons.place, color: Colors.blue),
                      title: Text(spot,
                          style: const TextStyle(fontSize: 15)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Recent Incidents
                  const Text(
                    "⚠️ Recent Incidents:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...city["recentIncidents"].map<Widget>(
                    (incident) => ListTile(
                      leading: const Icon(Icons.warning, color: Colors.red),
                      title: Text(incident,
                          style: const TextStyle(fontSize: 15)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ✅ Visit Suggestion
                  const Text(
                    "💡 Visit Suggestion:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.yellow.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.orange.shade300,
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info, color: Colors.orange),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            getVisitSuggestion(),
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}