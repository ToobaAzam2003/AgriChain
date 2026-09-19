import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'consumer_dashboard.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  void openRole(BuildContext context, String role) {
    if (role == 'Consumer') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ConsumerDashboard()),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen(selectedRole: role)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final roles = [
      ['Admin', Icons.admin_panel_settings, 'Manage users and records'],
      ['Producer', Icons.agriculture, 'Register and manage products'],
      ['Laboratory', Icons.science, 'Verify organic certifications'],
      ['Consumer', Icons.qr_code_scanner, 'Scan QR and verify product'],
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('AgriChain')),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose your role',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Access AgriChain according to your responsibility.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            Expanded(
              child: ListView.builder(
                itemCount: roles.length,
                itemBuilder: (context, index) {
                  final role = roles[index];

                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(18),
                      leading: CircleAvatar(
                        backgroundColor: Colors.green.shade50,
                        child: Icon(role[1] as IconData, color: Colors.green),
                      ),
                      title: Text(
                        role[0] as String,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(role[2] as String),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => openRole(context, role[0] as String),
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
