import 'package:flutter/material.dart';

import '../services/admin_service.dart';

class ManageLaboratoriesScreen extends StatefulWidget {
  const ManageLaboratoriesScreen({super.key});

  @override
  State<ManageLaboratoriesScreen> createState() =>
      _ManageLaboratoriesScreenState();
}

class _ManageLaboratoriesScreenState extends State<ManageLaboratoriesScreen> {
  final AdminService adminService = AdminService();
  final TextEditingController searchController = TextEditingController();

  late Future<List<dynamic>> laboratoriesFuture;

  String selectedStatus = 'All';
  String? updatingLaboratoryId;

  @override
  void initState() {
    super.initState();
    laboratoriesFuture = adminService.getAllLaboratories();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> refreshLaboratories() async {
    setState(() {
      laboratoriesFuture = adminService.getAllLaboratories();
    });

    await laboratoriesFuture;
  }

  Future<void> updateLaboratoryStatus({
    required Map<String, dynamic> laboratory,
    required bool approve,
  }) async {
    final laboratoryId = laboratory['_id']?.toString() ?? '';

    if (laboratoryId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laboratory ID is missing.')),
      );
      return;
    }

    setState(() {
      updatingLaboratoryId = laboratoryId;
    });

    try {
      final success = approve
          ? await adminService.approveLaboratory(laboratoryId)
          : await adminService.rejectLaboratory(laboratoryId);

      if (!mounted) return;

      if (!success) {
        throw Exception('Could not update laboratory status.');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve
                ? 'Laboratory approved successfully.'
                : 'Laboratory rejected successfully.',
          ),
        ),
      );

      await refreshLaboratories();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() {
          updatingLaboratoryId = null;
        });
      }
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      case 'Pending':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  List<dynamic> filterLaboratories(List<dynamic> laboratories) {
    final query = searchController.text.trim().toLowerCase();

    return laboratories.where((laboratory) {
      final status = laboratory['approvalStatus']?.toString() ?? 'Pending';

      final matchesStatus = selectedStatus == 'All' || status == selectedStatus;

      final searchableText = [
        laboratory['fullName'],
        laboratory['email'],
        laboratory['labAccreditationNumber'],
        laboratory['labLocation'],
        laboratory['contactNumber'],
        laboratory['laboratoryID'],
      ].whereType<Object>().join(' ').toLowerCase();

      final matchesSearch = query.isEmpty || searchableText.contains(query);

      return matchesStatus && matchesSearch;
    }).toList();
  }

  Widget informationRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: Colors.green),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              '$title: $value',
              style: const TextStyle(fontSize: 14, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget laboratoryCard(Map<String, dynamic> laboratory) {
    final laboratoryId = laboratory['_id']?.toString() ?? '';

    final status = laboratory['approvalStatus']?.toString() ?? 'Pending';

    final isUpdating = updatingLaboratoryId == laboratoryId;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.purple.withValues(alpha: 0.12),
                  child: const Icon(Icons.science, color: Colors.purple),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    laboratory['fullName']?.toString() ?? 'Unnamed Laboratory',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor(status).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor(status),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 25),
            informationRow(
              icon: Icons.email,
              title: 'Email',
              value: laboratory['email']?.toString() ?? 'N/A',
            ),
            informationRow(
              icon: Icons.verified,
              title: 'Accreditation',
              value: laboratory['labAccreditationNumber']?.toString() ?? 'N/A',
            ),
            informationRow(
              icon: Icons.location_on,
              title: 'Location',
              value: laboratory['labLocation']?.toString() ?? 'N/A',
            ),
            informationRow(
              icon: Icons.phone,
              title: 'Contact',
              value: laboratory['contactNumber']?.toString() ?? 'N/A',
            ),
            if (laboratory['laboratoryID'] != null)
              informationRow(
                icon: Icons.badge,
                title: 'Laboratory ID',
                value: laboratory['laboratoryID'].toString(),
              ),
            const SizedBox(height: 17),
            if (isUpdating)
              const Center(child: CircularProgressIndicator())
            else
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: status == 'Approved'
                          ? null
                          : () => updateLaboratoryStatus(
                              laboratory: laboratory,
                              approve: true,
                            ),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: status == 'Rejected'
                          ? null
                          : () => updateLaboratoryStatus(
                              laboratory: laboratory,
                              approve: false,
                            ),
                      icon: const Icon(Icons.close, color: Colors.white),
                      label: const Text(
                        'Reject',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Laboratories')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: searchController,
              onChanged: (_) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Search laboratory, email or location',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Approval status',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedStatus,
                  isDense: true,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                      value: 'All',
                      child: Text('All laboratories'),
                    ),
                    DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                    DropdownMenuItem(
                      value: 'Approved',
                      child: Text('Approved'),
                    ),
                    DropdownMenuItem(
                      value: 'Rejected',
                      child: Text('Rejected'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      selectedStatus = value;
                    });
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: laboratoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: refreshLaboratories,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final laboratories = filterLaboratories(snapshot.data ?? []);

                if (laboratories.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: refreshLaboratories,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 120),
                        Icon(
                          Icons.science_outlined,
                          size: 65,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 14),
                        Center(child: Text('No laboratories found.')),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: refreshLaboratories,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                    itemCount: laboratories.length,
                    itemBuilder: (context, index) {
                      return laboratoryCard(
                        Map<String, dynamic>.from(laboratories[index]),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
