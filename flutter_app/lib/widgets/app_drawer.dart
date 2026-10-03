import 'package:flutter/material.dart';

import '../screens/add_product_screen.dart';
import '../screens/product_list_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/blockchain_history_screen.dart';

class AppDrawer extends StatelessWidget {
  final Map<String, dynamic> userData;

  const AppDrawer({
    super.key,
    required this.userData,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              color: Colors.green,
            ),

            accountName: Text(
              userData['name'] ?? 'Producer',
            ),

            accountEmail: Text(
              userData['email'] ?? '',
            ),

            currentAccountPicture:
                const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                Icons.eco,
                color: Colors.green,
                size: 36,
              ),
            ),
          ),

          // ===============================
          // PROFILE
          // ===============================

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),

            onTap: () {
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(
                    userData: userData,
                  ),
                ),
              );
            },
          ),

          // ===============================
          // DASHBOARD
          // ===============================

          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),

            onTap: () {
              Navigator.pop(context);
            },
          ),

          // ===============================
          // REGISTER PRODUCT
          // ===============================

          ListTile(
            leading: const Icon(Icons.add_circle),
            title: const Text('Register Product'),

            onTap: () {
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddProductScreen(
                    userData: userData,
                  ),
                ),
              );
            },
          ),

          // ===============================
          // MANAGE PRODUCTS
          // ===============================

          ListTile(
            leading: const Icon(Icons.inventory),
            title: const Text('Manage Products'),

            onTap: () {
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductListScreen(
                    userData: userData,
                  ),
                ),
              );
            },
          ),

          // ===============================
          // BLOCKCHAIN HISTORY
          // ===============================

          ListTile(
            leading: const Icon(Icons.account_tree),
            title: const Text('Blockchain History'),

            onTap: () {
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      BlockchainHistoryScreen(
                    userData: userData,
                  ),
                ),
              );
            },
          ),

          const Spacer(),

          // ===============================
          // LOGOUT
          // ===============================

          ListTile(
            leading: const Icon(
              Icons.logout,
              color: Colors.red,
            ),

            title: const Text('Logout'),

            onTap: () {
              Navigator.popUntil(
                context,
                (route) => route.isFirst,
              );
            },
          ),
        ],
      ),
    );
  }
}
