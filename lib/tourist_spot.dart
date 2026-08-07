import 'package:flutter/material.dart';
import 'high_risk_zone_details_page.dart'; // ✅ keep details page

class TouristSpotPage extends StatefulWidget {
  const TouristSpotPage({Key? key}) : super(key: key);

  @override
  State<TouristSpotPage> createState() => _TouristSpotPageState();
}

class _TouristSpotPageState extends State<TouristSpotPage> {
  String selectedState = "Assam";
  String searchQuery = "";
  final TextEditingController searchController = TextEditingController();

  // Example data structure (UNCHANGED)
  final List<Map<String, dynamic>> cityData = const [
    {
      "name": "Guwahati",
      "touristNumber": 1200000,
      "spots": [
        "Kamakhya Temple",
        "Umananda Temple",
        "Brahmaputra Cruises",
        "Assam State Zoo"
      ],
      "crimeRate": 6.7,
      "disasterRisk": "Very High",
      "disasterColor": Colors.red,
      "recentIncidents": [
        "May 2025: Flash floods, multiple deaths & disruptions.",
        "Sep 2025: Triple murder case in Sipajhar."
      ]
    },
    {
      "name": "Kaziranga",
      "touristNumber": 300000,
      "spots": ["Kaziranga Safari", "Jeep/Elephant Safari", "Tea Garden Tours"],
      "crimeRate": 1.0,
      "disasterRisk": "High",
      "disasterColor": Colors.orange,
      "recentIncidents": [
        "June 2025: Flooding impacts park areas.",
        "May 2025: Limited access due to monsoon."
      ]
    },
    {
      "name": "Sivasagar",
      "touristNumber": 130000,
      "spots": [
        "Rang Ghar",
        "Talatal Ghar",
        "Sivasagar Tank"
      ],
      "crimeRate": 2.8,
      "disasterRisk": "High",
      "disasterColor": Colors.orange,
      "recentIncidents": [
        "May 2025: Heavy rains cause waterlogging.",
        "June 2025: Urban flooding affects tourists."
      ]
    },
    {
      "name": "Majuli",
      "touristNumber": 120000,
      "spots": [
        "Satras",
        "Mask-making villages",
        "Largest river island"
      ],
      "crimeRate": 1.0,
      "disasterRisk": "High",
      "disasterColor": Colors.orange,
      "recentIncidents": [
        "June 2025: Flooding erodes river banks.",
        "May 2025: Ferry disruptions due to high water."
      ]
    },
    {
      "name": "Jorhat",
      "touristNumber": 110000,
      "spots": [
        "Tea Gardens",
        "Gibbon Wildlife Sanctuary",
        "Raja Maidam"
      ],
      "crimeRate": 2.1,
      "disasterRisk": "High",
      "disasterColor": Colors.orange,
      "recentIncidents": [
        "June 2025: Flood warnings issued.",
        "May 2025: Local waterlogging affects roads."
      ]
    },
    {
      "name": "Dibrugarh",
      "touristNumber": 100000,
      "spots": [
        "Brahumaputra riverfront",
        "Bogibeel Bridge",
        "Namdapha NP Access"
      ],
      "crimeRate": 2.3,
      "disasterRisk": "High",
      "disasterColor": Colors.orange,
      "recentIncidents": [
        "Aug 2025: Businessman's murder case making headlines.",
        "June 2025: Flooding affects transportation."
      ]
    },
    {
      "name": "Tezpur",
      "touristNumber": 70000,
      "spots": [
        "Mahabhairav Temple",
        "Agnigarh",
        "Cole Park"
      ],
      "crimeRate": 1.5,
      "disasterRisk": "High",
      "disasterColor": Colors.orange,
      "recentIncidents": [
        "June 2025: Landslides during monsoon.",
        "May 2025: Bridge closures due to water level."
      ]
    },
    {
      "name": "Silchar",
      "touristNumber": 80000,
      "spots": [
        "Khaspur Ruins",
        "Maniharan Tunnel",
        "Barak Valley"
      ],
      "crimeRate": 2.1,
      "disasterRisk": "High",
      "disasterColor": Colors.orange,
      "recentIncidents": [
        "May/June 2025: Urban flooding covers town.",
        "June 2025: Relief camps set up for thousands."
      ]
    },
    {
      "name": "Haflong",
      "touristNumber": 45000,
      "spots": [
        "Jatinga Bird Mystery",
        "Haflong Lake",
        "Tribal culture"
      ],
      "crimeRate": 1.0,
      "disasterRisk": "Moderate",
      "disasterColor": Colors.yellow,
      "recentIncidents": [
        "June 2025: Landslide warnings issued.",
        "May 2025: Light flooding, mostly contained."
      ]
    },
    {
      "name": "Dhubri",
      "touristNumber": 30000,
      "spots": [
        "Gurudwara Sri Guru Tegh Bahadur Sahib",
        "Chakrashila Wildlife Sanctuary"
      ],
      "crimeRate": 3.5,
      "disasterRisk": "High",
      "disasterColor": Colors.orange,
      "recentIncidents": [
        "May/June 2025: River flooding impacts villages.",
        "June 2025: Displacement of hundreds."
      ]
    },
    {
      "name": "Barpeta",
      "touristNumber": 50000,
      "spots": [
        "Barpeta Satra",
        "Manas NP (gateway)"
      ],
      "crimeRate": 3.2,
      "disasterRisk": "Severe",
      "disasterColor": Colors.red,
      "recentIncidents": [
        "June 2025: Severe flooding, mass evacuation.",
        "May 2025: Erosion damages river banks."
      ]
    },
    {
      "name": "Kokrajhar",
      "touristNumber": 25000,
      "spots": [
        "Chakrashila Wildlife Sanctuary",
        "Manas NP (adjacent)"
      ],
      "crimeRate": 3.9,
      "disasterRisk": "High",
      "disasterColor": Colors.orange,
      "recentIncidents": [
        "May 2025: Community unrest after major crime event.",
        "June 2025: Flood warnings along river."
      ]
    },
    {
      "name": "Bongaigaon",
      "touristNumber": 30000,
      "spots": [
        "Rock Cut Caves",
        "Kachari Fort"
      ],
      "crimeRate": 2.0,
      "disasterRisk": "High",
      "disasterColor": Colors.orange,
      "recentIncidents": [
        "June 2025: Flooding damages farmlands.",
        "May 2025: Relief camps set up after monsoon."
      ]
    },
    {
      "name": "Nagaon",
      "touristNumber": 60000,
      "spots": [
        "Bordowa Satra",
        "Samaguri Beel"
      ],
      "crimeRate": 1.7,
      "disasterRisk": "High",
      "disasterColor": Colors.orange,
      "recentIncidents": [
        "June 2025: Floods disrupt transport.",
        "May 2025: Temporary closure of some tourist spots."
      ]
    },
    {
      "name": "Tinsukia",
      "touristNumber": 30000,
      "spots": [
        "Digboi Oil Museum",
        "Centenary Park"
      ],
      "crimeRate": 1.8,
      "disasterRisk": "High",
      "disasterColor": Colors.orange,
      "recentIncidents": [
        "May 2025: Flood warnings after heavy rain.",
        "June 2025: Moderate waterlogging reported."
      ]
    },
  ];

   @override
  Widget build(BuildContext context) {
    // Filter cities based on search query
    final filteredCities = cityData.where((city) {
      final name = city["name"].toString().toLowerCase();
      return name.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Tourist Cities & Safety",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 23, 101, 179), // deep indigo-blue
            Color.fromARGB(255, 52, 129, 206), // blue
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
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1976D2), 
              Color(0xFF64B5F6),
              Color(0xFFB3E5FC),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // 🔽 Dropdown
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: DropdownButtonFormField<String>(
                initialValue: selectedState,
                dropdownColor: Colors.white,
                decoration: InputDecoration(
                    labelText: "Search by State",
                    labelStyle: const TextStyle(fontSize: 20),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                items: const [
                  DropdownMenuItem(value: "Assam", child: Text("Assam")),
                ],
                onChanged: (value) {
                  setState(() => selectedState = value!);
                },
              ),
            ),

            // 🔍 Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: "Search for a city...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onChanged: (val) {
                  setState(() => searchQuery = val);
                },
              ),
            ),

            // 📋 City List
            Expanded(
              child: ListView.builder(
                itemCount: filteredCities.length,
                itemBuilder: (context, idx) {
                  final city = filteredCities[idx];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              HighRiskZoneDetailsPage(city: city),
                        ),
                      );
                    },
                    child: Card(
                      color: Colors.white.withOpacity(0.9),
                      margin: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 14),
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Circular Disaster UI
                            Container(
                              width: 64,
                              height: 64,
                              alignment: Alignment.center,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundColor: city["disasterColor"],
                                  ),
                                  Text(
                                    city["disasterRisk"],
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            // City details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(city["name"],
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      )),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Tourists: ${city["touristNumber"]}\n"
                                    "Crime Rate: ${city["crimeRate"]}%\n"
                                    "Spots: ${city["spots"].length} (${city["spots"].join(", ")})",
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                  const SizedBox(height: 8),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Recent Incidents:",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14),
                                      ),
                                      for (var incident
                                          in city["recentIncidents"])
                                        Text("• $incident",
                                            style:
                                                const TextStyle(fontSize: 13)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );      
  }
} 
