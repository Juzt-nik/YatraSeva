import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'sign_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class ChatBotPage extends StatefulWidget {
  const ChatBotPage({super.key});

  @override
  State<ChatBotPage> createState() => _ChatBotPageState();
}

class _ChatBotPageState extends State<ChatBotPage> {
  final List<Map<String, String>> messages = [];
  final TextEditingController _controller = TextEditingController();

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      messages.add({"sender": "user", "text": text});
    });
    String reply;
    if (text.toLowerCase().contains("spot")) {
      reply = "🌍 You can visit City Park, Museum, and Riverside Temple.";
    } else if (text.toLowerCase().contains("risk")) {
      reply = "⚠️ High-risk zones nearby: Old Market Area, River Bank after dark.";
    } else if (text.toLowerCase().contains("safety")) {
      reply = "✅ Always keep your belongings safe and avoid late-night travel.";
    } else {
      reply = "🤖 I'll learn more soon! For now, ask about spots, risks, or safety.";
    }
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        messages.add({"sender": "bot", "text": reply});
      });
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ChatBot"),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isUser = msg["sender"] == "user";
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blue[100] : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(msg["text"] ?? ""),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Type your message...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: () => _sendMessage(_controller.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardPageState extends State<DashboardPage> {
  String email = "aj3542@gmail.com";
  String phone = "+91 9876956701";
  String nationality = "Indian";
  String digitalId = "T043";
  String? altPhone;

  Future<void> _sendPanicLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      print("🚨 PANIC ALERT: Tourist at "
          "Lat: ${position.latitude}, Lng: ${position.longitude}");
    } catch (e) {
      debugPrint("Error getting location for panic: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not get location for panic.")),
      );
    }
  }

  void _editAltPhone() {
    TextEditingController controller =
        TextEditingController(text: altPhone ?? "");
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Alternate Phone"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
              labelText: "Alternate Phone", hintText: "+91 XXXXX XXXXX"),
          keyboardType: TextInputType.phone,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                altPhone = controller.text.trim();
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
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
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: const Text("Aryan"),
              accountEmail: Text("Digital ID: $digitalId"),
              currentAccountPicture: const CircleAvatar(
                radius: 28,
                backgroundImage: AssetImage("assets/tourist.jpg"),
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1976D2), Color(0xFF64B5F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text("Dashboard"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.place),
              title: const Text("Tourist Spot Safety"),
              onTap: () => Navigator.pushNamed(context, '/touristspots'),
            ),
            ListTile(
              leading: const Icon(Icons.alt_route),
              title: const Text("Travel Plan"),
              onTap: () => Navigator.pushNamed(context, '/travelplan'),
            ),
            ListTile(
              leading: const Icon(Icons.add_location_alt),
              title: const Text("Plan New Trip Itinerary"),
              onTap: () => Navigator.pushNamed(context, '/plantrip'),
            ),
           ListTile(
              leading: const Icon(Icons.event),
              title: const Text("Trip Itinerary"),
              onTap: () => Navigator.pushNamed(context, '/tripitinerary'),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const SignPage()),
                );
              },
            ),
          ],
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity, // Added this to ensure full height coverage
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1976D2), Color(0xFF64B5F6), Color(0xFFB3E5FC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile Card with semi-transparent background
              Card(
                elevation: 8,
                color: Colors.white.withOpacity(0.95), // Semi-transparent white
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 60,
                        backgroundImage: AssetImage("assets/tourist.jpg"),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Aryan",
                        style: TextStyle(
                            fontSize: 26, fontWeight: FontWeight.bold),
                      ),
                      Text("Digital ID: T043",
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 16)),
                      const SizedBox(height: 12),
                      QrImageView(
                        data: digitalId,
                        version: QrVersions.auto,
                        size: 120.0,
                        backgroundColor: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Info Cards with semi-transparent background
              InfoCard(label: "Email", value: email),
              InfoCard(label: "Phone", value: phone),
              InfoCard(label: "Nationality", value: nationality),

              // Editable Alternate Phone with semi-transparent background
              Card(
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                color: Colors.white.withOpacity(0.95), // Semi-transparent white
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Alternate Phone",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18)),
                      Row(
                        children: [
                          Text(altPhone ?? "Not added",
                              style: const TextStyle(fontSize: 16)),
                          IconButton(
                            onPressed: _editAltPhone,
                            icon: const Icon(Icons.edit, color: Colors.blue),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 100), // Added extra space at bottom for floating buttons
            ],
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: "chatbot",
            backgroundColor: Colors.blue,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChatBotPage()),
              );
            },
            child: const Icon(Icons.support_agent, color: Colors.white),
            tooltip: "🤖 ChatBot",
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: "panic",
            backgroundColor: Colors.red,
            onPressed: () {
              _sendPanicLocation();
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("🚨 Panic Alert"),
                  content: const Text(
                      "Panic alert raised! Authorities notified."),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("OK"),
                    ),
                  ],
                ),
              );
            },
            child: const Icon(Icons.warning, color: Colors.white),
            tooltip: "🚨 Panic",
          ),
        ],
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  final String label;
  final String value;

  const InfoCard({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      color: Colors.white.withOpacity(0.95), // Semi-transparent white
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 18)),
            Text(value, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}