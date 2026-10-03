import 'package:flutter/material.dart';

import '../models/laboratory_model.dart';
import '../services/laboratory_service.dart';
import '../services/product_service.dart';

class AddProductScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const AddProductScreen({
    super.key,
    required this.userData,
  });

  @override
  State<AddProductScreen> createState() =>
      _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final productNameController = TextEditingController();

  final descriptionController = TextEditingController();

  final productionDateController = TextEditingController();

  bool isLoading = false;

  bool isLoadingLaboratories = true;

  String? selectedLaboratoryID;

  String selectedCategory = "Honey";

  List<Laboratory> laboratories = [];

  final List<String> categories = [
   "Honey",
   "Milk",
    "Wheat",
    "Rice",
    "Eggs",
  ];

  // =====================================================
  // Initialize Screen
  // =====================================================

  @override
  void initState() {
    super.initState();

    loadApprovedLaboratories();
  }

  // =====================================================
  // Load Approved Laboratories
  // =====================================================

  Future<void> loadApprovedLaboratories() async {
    try {
      final result =
          await LaboratoryService.getApprovedLaboratories();

      if (!mounted) return;

      setState(() {
        laboratories = result;
        isLoadingLaboratories = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingLaboratories = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to load laboratories: $e',
          ),
        ),
      );
    }
  }

  // =====================================================
  // Pick Harvest Date
  // =====================================================

  Future<void> pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      productionDateController.text =
          "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
    }
  }

  // =====================================================
  // Register Product
  // =====================================================

  Future<void> addProduct() async {
    if (productNameController.text.trim().isEmpty ||
        productionDateController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please fill all required fields.",
          ),
        ),
      );

      return;
    }

    // ===================================================
    // Validate Laboratory Selection
    // ===================================================

    if (selectedLaboratoryID == null ||
        selectedLaboratoryID!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please select a laboratory.",
          ),
        ),
      );

      return;
    }

    // ===================================================
    // Debug
    // ===================================================

    debugPrint("========== USER DATA ==========");
    debugPrint(widget.userData.toString());

    debugPrint(
      "Producer ID: ${widget.userData["producerID"]}",
    );

    debugPrint(
      "Selected Laboratory ID: $selectedLaboratoryID",
    );

    // ===================================================
    // Product Data
    // ===================================================

    final product = {
      "productName":
          productNameController.text.trim(),

      "category":
          selectedCategory,

      "producerID":
          widget.userData["producerID"],

      "laboratoryID":
          selectedLaboratoryID,

      "harvestDate":
          productionDateController.text.trim(),

      "description":
          descriptionController.text.trim(),
    };

    debugPrint("========== PRODUCT ==========");
    debugPrint(product.toString());

    setState(() {
      isLoading = true;
    });

    try {
      await ProductService.addProduct(product);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Product registered successfully.",
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // =====================================================
  // Text Field Widget
  // =====================================================

  Widget inputField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // Laboratory Dropdown
  // =====================================================

  Widget laboratoryDropdown() {
    if (isLoadingLaboratories) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 20),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: "Laboratory",
            prefixIcon: Icon(Icons.science),
            border: OutlineInputBorder(),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              ),
              SizedBox(width: 12),
              Text("Loading approved laboratories..."),
            ],
          ),
        ),
      );
    }

    if (laboratories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: "Laboratory",
            prefixIcon: const Icon(Icons.science),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            "No approved laboratories available.",
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: DropdownButtonFormField<String>(
        value: selectedLaboratoryID,
        decoration: InputDecoration(
          labelText: "Select Laboratory",
          prefixIcon: const Icon(Icons.science),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        items: laboratories.map((laboratory) {
          return DropdownMenuItem<String>(
            value: laboratory.laboratoryID,
            child: Text(
              laboratory.fullName,
            ),
          );
        }).toList(),
        onChanged: isLoading
            ? null
            : (value) {
                setState(() {
                  selectedLaboratoryID = value;
                });
              },
      ),
    );
  }

  // =====================================================
  // Dispose
  // =====================================================

  @override
  void dispose() {
    productNameController.dispose();
    descriptionController.dispose();
    productionDateController.dispose();

    super.dispose();
  }

  // =====================================================
  // Build
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Register Product"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(
                  Icons.eco,
                  size: 70,
                  color: Colors.green,
                ),

                const SizedBox(height: 12),

                const Text(
                  "Register Organic Product",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 24),

                inputField(
                  "Product Name",
                  productNameController,
                  Icons.inventory,
                ),

                inputField(
                  "Product Description",
                  descriptionController,
                  Icons.description,
                ),

                inputField(
                  "Harvest Date",
                  productionDateController,
                  Icons.date_range,
                  readOnly: true,
                  onTap: pickDate,
                ),

                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 20,
                  ),
                  child: DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: "Category",
                      prefixIcon:
                          const Icon(Icons.category),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                    items: categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: isLoading
                        ? null
                        : (value) {
                            setState(() {
                              selectedCategory =
                                  value!;
                            });
                          },
                  ),
                ),

                // =================================================
                // Laboratory Selection
                // =================================================

                laboratoryDropdown(),

                const SizedBox(height: 4),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed:
                        isLoading ||
                                isLoadingLaboratories ||
                                laboratories.isEmpty
                            ? null
                            : addProduct,
                    icon: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.add),
                    label: Text(
                      isLoading
                          ? "Submitting..."
                          : "Register Product",
                      style: const TextStyle(
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}