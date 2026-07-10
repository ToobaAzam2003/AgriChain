import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final Map<String, dynamic> userData;

  const ProfileScreen({super.key, required this.userData});

  Widget row(String title, String value, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.green),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 45,
              backgroundColor: Colors.green.shade50,
              child: const Icon(Icons.person, size: 55, color: Colors.green),
            ),
            const SizedBox(height: 20),

            row('Name', userData['name'] ?? 'N/A', Icons.person),
            row('Email', userData['email'] ?? 'N/A', Icons.email),
            row('Role', userData['role'] ?? 'N/A', Icons.badge),
            row('License Number', userData['licenseNumber'] ?? 'N/A', Icons.verified),
            row('Location', userData['location'] ?? 'N/A', Icons.location_on),
            row('Contact', userData['contact'] ?? 'N/A', Icons.phone),
          ],
        ),
      ),
    );
  }
}