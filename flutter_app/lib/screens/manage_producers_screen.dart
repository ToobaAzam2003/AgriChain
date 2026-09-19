import 'package:flutter/material.dart';

import '../services/admin_service.dart';

class ManageProducersScreen extends StatefulWidget {
  const ManageProducersScreen({super.key});

  @override
  State<ManageProducersScreen> createState() => _ManageProducersScreenState();
}

class _ManageProducersScreenState extends State<ManageProducersScreen> {
  final AdminService adminService = AdminService();

  final TextEditingController searchController = TextEditingController();

  late Future<List<dynamic>> producersFuture;

  String selectedStatus = 'All';
  String? updatingProducerId;

  @override
  void initState() {
    super.initState();
    producersFuture = adminService.getAllProducers();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> refreshProducers() async {
    setState(() {
      producersFuture = adminService.getAllProducers();
    });

    await producersFuture;
  }

  Future<void> updateProducerStatus({
    required Map<String, dynamic> producer,
    required bool approve,
  }) async {
    final producerId = producer['_id']?.toString() ?? '';

    if (producerId.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Producer ID is missing.')));
      return;
    }

    setState(() {
      updatingProducerId = producerId;
    });

    try {
      final success = approve
          ? await adminService.approveProducer(producerId)
          : await adminService.rejectProducer(producerId);

      if (!mounted) return;

      if (!success) {
        throw Exception('Could not update producer status.');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve
                ? 'Producer approved successfully.'
                : 'Producer rejected successfully.',
          ),
        ),
      );

      await refreshProducers();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() {
          updatingProducerId = null;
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

  List<dynamic> filterProducers(List<dynamic> producers) {
    final query = searchController.text.trim().toLowerCase();

    return producers.where((producer) {
      final status = producer['approvalStatus']?.toString() ?? 'Pending';

      final matchesStatus = selectedStatus == 'All' || status == selectedStatus;

      final searchableText = [
        producer['_id'],
        producer['fullName'],
        producer['email'],
        producer['farmLicenseNumber'],
        producer['farmLocation'],
        producer['contactNumber'],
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

  Widget producerCard(Map<String, dynamic> producer) {
    final producerId = producer['_id']?.toString() ?? '';

    final status = producer['approvalStatus']?.toString() ?? 'Pending';

    final isUpdating = updatingProducerId == producerId;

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
                  backgroundColor: Colors.green.withValues(alpha: 0.12),
                  child: const Icon(Icons.agriculture, color: Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    producer['fullName']?.toString() ?? 'Unnamed Producer',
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
              value: producer['email']?.toString() ?? 'N/A',
            ),
            informationRow(
              icon: Icons.verified,
              title: 'Farm Licence',
              value: producer['farmLicenseNumber']?.toString() ?? 'N/A',
            ),
            informationRow(
              icon: Icons.location_on,
              title: 'Farm Location',
              value: producer['farmLocation']?.toString() ?? 'N/A',
            ),
            informationRow(
              icon: Icons.phone,
              title: 'Contact',
              value: producer['contactNumber']?.toString() ?? 'N/A',
            ),
            informationRow(
              icon: Icons.badge,
              title: 'Producer ID',
              value: producerId.isEmpty ? 'N/A' : producerId,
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
                          : () => updateProducerStatus(
                              producer: producer,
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
                          : () => updateProducerStatus(
                              producer: producer,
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
      appBar: AppBar(title: const Text('Manage Producers')),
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
                hintText: 'Search producer, email or licence',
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
                      child: Text('All producers'),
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
              future: producersFuture,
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
                            onPressed: refreshProducers,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final producers = filterProducers(snapshot.data ?? []);

                if (producers.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: refreshProducers,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 120),
                        Icon(
                          Icons.agriculture_outlined,
                          size: 65,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 14),
                        Center(child: Text('No producers found.')),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: refreshProducers,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                    itemCount: producers.length,
                    itemBuilder: (context, index) {
                      return producerCard(
                        Map<String, dynamic>.from(producers[index]),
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
