import 'package:flutter/material.dart';
import '../services/product_service.dart';

class AddProductScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const AddProductScreen({super.key, required this.userData});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final productNameController = TextEditingController();
  final originController = TextEditingController();
  final productionDateController = TextEditingController();

  String selectedFarmingMethod = 'Organic Farming';
  bool isLoading = false;

  final List<String> farmingMethods = [
    'Organic Farming',
    'Natural Farming',
    'Hydroponic Farming',
    'Greenhouse Farming',
  ];

  Future<void> pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDate: DateTime.now(),
    );

    if (pickedDate != null) {
      productionDateController.text =
      '${pickedDate.day}/${pickedDate.month}/${pickedDate.year}';
    }
  }

  Future<void> addProduct() async {
    if (productNameController.text.isEmpty ||
        originController.text.isEmpty ||
        productionDateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final product = {
        "productID": DateTime.now().millisecondsSinceEpoch.toString(),
        "productName": productNameController.text,
        "category": selectedFarmingMethod,
        "producerID": widget.userData['_id'],
        "producerName": widget.userData['name'],
        "producerEmail": widget.userData['email'],
        "farmLocation": originController.text,
        "harvestDate": productionDateController.text,
        "description": selectedFarmingMethod,
      };

      await ProductService.addProduct(product);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product added successfully')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Widget inputField(String label, TextEditingController controller, IconData icon,
      {bool readOnly = false, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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

  @override
  void dispose() {
    productNameController.dispose();
    originController.dispose();
    productionDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Product'),
        backgroundColor: Colors.green,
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
                const Icon(Icons.eco, size: 70, color: Colors.green),
                const SizedBox(height: 12),
                const Text(
                  'Register Organic Product',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),

                inputField('Product Name', productNameController, Icons.inventory),
                inputField('Origin / Farm Location', originController, Icons.location_on),
                inputField(
                  'Production Date',
                  productionDateController,
                  Icons.date_range,
                  readOnly: true,
                  onTap: pickDate,
                ),

                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: DropdownButtonFormField<String>(
                    value: selectedFarmingMethod,
                    decoration: InputDecoration(
                      labelText: 'Farming Method',
                      prefixIcon: const Icon(Icons.agriculture),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: farmingMethods.map((method) {
                      return DropdownMenuItem(
                        value: method,
                        child: Text(method),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedFarmingMethod = value!;
                      });
                    },
                  ),
                ),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : addProduct,
                    icon: isLoading
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Icon(Icons.add),
                    label: Text(
                      isLoading ? 'Submitting...' : 'Submit Product',
                      style: const TextStyle(fontSize: 18),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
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