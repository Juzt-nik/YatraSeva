import 'package:flutter/material.dart';
import 'sign_page.dart';

class AuthoritiesDashboardPage extends StatefulWidget {
  const AuthoritiesDashboardPage({super.key});

  @override
  State<AuthoritiesDashboardPage> createState() =>
      _AuthoritiesDashboardPageState();
}

class _AuthoritiesDashboardPageState extends State<AuthoritiesDashboardPage> {
  String employerId = "A-123456";
  String post = "Security Officer";
  String department = "Tourist Safety Department";

  void _editProfile() {
    showDialog(
      context: context,
      builder: (context) {
        TextEditingController postCtrl = TextEditingController(text: post);
        TextEditingController deptCtrl =
            TextEditingController(text: department);

        return AlertDialog(
          title: const Text("Edit Profile"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: postCtrl,
                  decoration: const InputDecoration(labelText: "Post")),
              TextField(
                  controller: deptCtrl,
                  decoration: const InputDecoration(labelText: "Department")),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  post = postCtrl.text;
                  department = deptCtrl.text;
                });
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Authorities Dashboard")),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              accountName: Text("Officer Ranger"),
              accountEmail: Text("Employer ID: A-123456"),
              currentAccountPicture: CircleAvatar(
                radius: 28,
                backgroundImage: AssetImage("assets/authority.jpg"),
              ),
              decoration: BoxDecoration(color: Colors.blue),
            ),
            ListTile(
                leading: const Icon(Icons.report),
                title: const Text("Incident Reports")),
            ListTile(
                leading: const Icon(Icons.search),
                title: const Text("Search Tourist")),
            ListTile(
                leading: const Icon(Icons.help),
                title: const Text("Nearby Help")),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: () {
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (context) => const SignPage()));
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 60,
              backgroundImage: AssetImage("assets/authority.jpg"),
            ),
            const SizedBox(height: 12),
            const Text("Officer Ranger",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text("Employer ID: $employerId",
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Table(
                  columnWidths: const {0: IntrinsicColumnWidth()},
                  children: [
                    TableRow(children: [
                      const Text("Post:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18)),
                      Text(post, style: const TextStyle(fontSize: 16))
                    ]),
                    TableRow(children: [
                      const Text("Department:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18)),
                      Text(department, style: const TextStyle(fontSize: 16))
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _editProfile,
              icon: const Icon(Icons.edit),
              label: const Text("Edit Profile"),
            )
          ],
        ),
      ),
    );
  }
}
