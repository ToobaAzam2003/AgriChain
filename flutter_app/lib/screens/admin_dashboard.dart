import 'package:flutter/material.dart';
import 'admin_approval_screen.dart';
import '../services/admin_service.dart';
import 'manage_laboratories_screen.dart';
import 'manage_products_screen.dart';
import 'manage_producers_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final AdminService adminService = AdminService();

  Widget adminCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color color = Colors.green,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        contentPadding: const EdgeInsets.all(18),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }

  Widget statCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: adminService.getPendingRequests(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final users = snapshot.data ?? [];

          final pending = users.length;

          final producers = users.where((u) => u['role'] == 'Producer').length;

          final labs = users.where((u) => u['role'] == 'Laboratory').length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.admin_panel_settings,
                        color: Colors.white,
                        size: 45,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Welcome Admin',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Verify licensed producers and laboratories.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: [
                    statCard(
                      'Pending',
                      pending.toString(),
                      Icons.pending_actions,
                      Colors.orange,
                    ),
                    statCard(
                      'Pending Producers',
                      producers.toString(),
                      Icons.agriculture,
                      Colors.blue,
                    ),
                    statCard(
                      'Pending Labs',
                      labs.toString(),
                      Icons.science,
                      Colors.purple,
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                adminCard(
                  icon: Icons.verified_user,
                  title: 'Pending Approvals',
                  subtitle: 'Approve or reject licensed users',
                  color: Colors.orange,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminApprovalScreen(),
                      ),
                    );

                    setState(() {});
                  },
                ),

                adminCard(
                  icon: Icons.agriculture,
                  title: 'Manage Producers',
                  subtitle: 'View and manage registered producers',
                  color: Colors.green,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ManageProducersScreen(),
                      ),
                    );

                    if (!mounted) return;

                    setState(() {});
                  },
                ),

                adminCard(
                  icon: Icons.science,
                  title: 'Manage Laboratories',
                  subtitle: 'View and manage registered laboratories',
                  color: Colors.purple,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ManageLaboratoriesScreen(),
                      ),
                    );

                    if (!mounted) return;

                    setState(() {});
                  },
                ),

                adminCard(
                  icon: Icons.inventory_2,
                  title: 'Manage Products',
                  subtitle: 'View products, verification status and journey',
                  color: Colors.blue,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ManageProductsScreen(),
                      ),
                    );

                    if (!mounted) return;

                    setState(() {});
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
