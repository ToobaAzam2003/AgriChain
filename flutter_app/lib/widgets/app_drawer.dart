import 'package:flutter/material.dart';
import '../screens/add_product_screen.dart';
import '../screens/product_list_screen.dart';
import '../screens/profile_screen.dart';

class AppDrawer extends StatelessWidget {
  final Map<String, dynamic> userData;

  const AppDrawer({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
           UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.green),
            accountName: Text(userData['name'] ?? 'Producer'),
            accountEmail: Text(userData['email'] ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.eco, color: Colors.green, size: 36),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(userData: userData),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () => Navigator.pop(context),
          ),

          ListTile(
            leading: const Icon(Icons.add_circle),
            title: const Text('Register Product'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddProductScreen(userData: userData),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.inventory),
            title: const Text('Manage Products'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductListScreen(userData: userData),
                ),
              );
            },
          ),

          const ListTile(
            leading: Icon(Icons.verified),
            title: Text('Verification Requests'),
          ),

          const ListTile(
            leading: Icon(Icons.account_tree),
            title: Text('Blockchain History'),
          ),

          const Spacer(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout'),
            onTap: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }
}