import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final Map<String, dynamic> userData;

  const ProfileScreen({super.key, required this.userData});

  String getValue(List<String> possibleKeys) {
    for (final key in possibleKeys) {
      final value = userData[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return 'N/A';
  }

  Widget profileRow(String title, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.green),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = getValue(['fullName', 'name', 'laboratoryName']);

    final email = getValue(['email']);

    final role = getValue(['role']);

    final licenseNumber = getValue([
      'farmLicenseNumber',
      'licenseNumber',
      'laboratoryLicenseNumber',
      'labLicenseNumber',
    ]);

    final location = getValue([
      'farmLocation',
      'location',
      'laboratoryAddress',
      'address',
    ]);

    final contact = getValue(['contactNumber', 'contact', 'phone']);

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            CircleAvatar(
              radius: 45,
              backgroundColor: Colors.green.shade50,
              child: const Icon(Icons.person, size: 55, color: Colors.green),
            ),
            const SizedBox(height: 20),
            profileRow('Name', name, Icons.person),
            profileRow('Email', email, Icons.email),
            profileRow('Role', role, Icons.badge),
            profileRow('License Number', licenseNumber, Icons.verified),
            profileRow('Location', location, Icons.location_on),
            profileRow('Contact', contact, Icons.phone),
          ],
        ),
      ),
    );
  }
}
