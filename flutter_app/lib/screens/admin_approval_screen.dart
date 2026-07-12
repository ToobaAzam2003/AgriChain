import 'package:flutter/material.dart';
import '../services/admin_service.dart';

class AdminApprovalScreen extends StatefulWidget {
  const AdminApprovalScreen({super.key});

  @override
  State<AdminApprovalScreen> createState() =>
      _AdminApprovalScreenState();
}

class _AdminApprovalScreenState extends State<AdminApprovalScreen> {

  final AdminService adminService = AdminService();

  late Future<List<dynamic>> pendingUsers;

  @override
  void initState() {
    super.initState();
    pendingUsers = adminService.getPendingRequests();
  }

  Future<void> refreshList() async {
    setState(() {
      pendingUsers = adminService.getPendingRequests();
    });
  }

  Future<void> approve(dynamic user) async {

    try {

      if (user['role'] == 'Producer') {

        await adminService.approveProducer(
          user['_id'],
        );

      } else {

        await adminService.approveLaboratory(
          user['_id'],
        );

      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("User approved successfully."),
        ),
      );

      await refreshList();

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );

    }

  }

  Future<void> reject(dynamic user) async {

    try {

      if (user['role'] == 'Producer') {

        await adminService.rejectProducer(
          user['_id'],
        );

      } else {

        await adminService.rejectLaboratory(
          user['_id'],
        );

      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("User rejected successfully."),
        ),
      );

      await refreshList();

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );

    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text('Pending Approvals'),
      ),

      body: FutureBuilder<List<dynamic>>(

        future: pendingUsers,

        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {

            return const Center(
              child: CircularProgressIndicator(),
            );

          }

          if (snapshot.hasError) {

            return Center(
              child: Text(snapshot.error.toString()),
            );

          }

          final users = snapshot.data ?? [];

          if (users.isEmpty) {

            return const Center(
              child: Text(
                'No pending registrations',
              ),
            );

          }

          return ListView.builder(

            padding: const EdgeInsets.all(16),

            itemCount: users.length,

            itemBuilder: (context, index) {

              final user = users[index];

              return Card(

                child: Padding(

                  padding: const EdgeInsets.all(16),

                  child: Column(

                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      Text(

                        user['fullName'] ??
                            'Unknown User',

                        style: const TextStyle(

                          fontSize: 18,

                          fontWeight:
                          FontWeight.bold,

                        ),

                      ),

                      const SizedBox(height: 6),

                      Text(
                        'Email: ${user['email']}',
                      ),

                      Text(
                        'Role: ${user['role']}',
                      ),

                      if (user['role'] == 'Producer')
                        Text(
                          'License: ${user['farmLicenseNumber']}',
                        )
                      else
                        Text(
                          'Accreditation: ${user['labAccreditationNumber']}',
                        ),

                      if (user['role'] == 'Producer')
                        Text(
                          'Location: ${user['farmLocation']}',
                        )
                      else
                        Text(
                          'Location: ${user['labLocation']}',
                        ),

                      Text(
                        'Contact: ${user['contactNumber']}',
                      ),

                      const SizedBox(height: 14),

                      Row(

                        children: [

                          Expanded(

                            child: ElevatedButton(

                              onPressed: () =>
                                  approve(user),

                              child: const Text(
                                'Approve',
                              ),

                            ),

                          ),

                          const SizedBox(width: 10),

                          Expanded(

                            child: ElevatedButton(

                              onPressed: () =>
                                  reject(user),

                              style:
                              ElevatedButton.styleFrom(

                                backgroundColor:
                                Colors.red,

                              ),

                              child: const Text(
                                'Reject',
                              ),

                            ),

                          ),

                        ],

                      ),

                    ],

                  ),

                ),

              );

            },

          );

        },

      ),

    );

  }

}