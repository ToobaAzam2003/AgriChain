import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_stat_card.dart';
import '../widgets/dashboard_action_card.dart';
import 'add_product_screen.dart';
import 'product_list_screen.dart';

class ProducerDashboard extends StatefulWidget {
  final Map<String, dynamic> userData;

  const ProducerDashboard({super.key, required this.userData});

  @override
  State<ProducerDashboard> createState() => _ProducerDashboardState();
}

class _ProducerDashboardState extends State<ProducerDashboard> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Producer Dashboard'),
      ),
      drawer: AppDrawer(userData: widget.userData),
      body: FutureBuilder<List<Product>>(
        future: ProductService.getProducts(
          producerEmail: widget.userData['email'],
        ),
        builder: (context, snapshot) {
          final products = snapshot.data ?? [];

          final requests = products
              .where((p) => p.certificationStatus == 'Verification Requested')
              .length;

          final verified = products
              .where((p) => p.certificationStatus == 'Certified')
              .length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const DashboardHeader(
                  title: 'Welcome Producer',
                  subtitle:
                  'Manage your organic products securely with blockchain technology.',
                ),

                const SizedBox(height: 22),

                if (snapshot.connectionState == ConnectionState.waiting)
                  const CircularProgressIndicator(),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                  children: [
                    DashboardStatCard(
                      icon: Icons.inventory,
                      title: 'Products',
                      value: products.length.toString(),
                      color: Colors.green,
                    ),
                    DashboardStatCard(
                      icon: Icons.pending_actions,
                      title: 'Requests',
                      value: requests.toString(),
                      color: Colors.orange,
                    ),
                    DashboardStatCard(
                      icon: Icons.verified,
                      title: 'Verified',
                      value: verified.toString(),
                      color: Colors.blue,
                    ),
                    DashboardStatCard(
                      icon: Icons.account_tree,
                      title: 'Blockchain',
                      value: '0',
                      color: Colors.purple,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                DashboardActionCard(
                  icon: Icons.add_circle,
                  title: 'Register Product',
                  subtitle: 'Add new certified organic products',
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddProductScreen(userData: widget.userData),
                      ),
                    );
                    setState(() {});
                  },
                ),

                DashboardActionCard(
                  icon: Icons.inventory_2,
                  title: 'Manage Products',
                  subtitle: 'View, update and delete products',
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductListScreen(userData: widget.userData),
                      ),
                    );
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