/*import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;

  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  late TextEditingController productNameController;
  late TextEditingController originController;
  late TextEditingController productionDateController;
  late String selectedFarmingMethod;

  bool isLoading = false;

  final List<String> farmingMethods = [
    'Organic Farming',
    'Natural Farming',
    'Hydroponic Farming',
    'Greenhouse Farming',
  ];

  @override
  void initState() {
    super.initState();
    productNameController = TextEditingController(text: widget.product.productName);
    originController = TextEditingController(text: widget.product.origin);
    productionDateController = TextEditingController(text: widget.product.productionDate);
    selectedFarmingMethod = widget.product.farmingMethod;
  }

  Future<void> saveChanges() async {
    setState(() => isLoading = true);

    final updatedProduct = Product(
      id: widget.product.id,
      productName: productNameController.text,
      origin: originController.text,
      productionDate: productionDateController.text,
      farmingMethod: selectedFarmingMethod,
      certificationStatus: widget.product.certificationStatus,
      producerName: widget.product.producerName,
    );

    try {
      await ProductService.updateProduct(updatedProduct);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product updated successfully')),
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

  @override
  void dispose() {
    productNameController.dispose();
    originController.dispose();
    productionDateController.dispose();
    super.dispose();
  }

  Widget inputField(String label, TextEditingController controller, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Product'), backgroundColor: Colors.green),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            inputField('Product Name', productNameController, Icons.inventory),
            inputField('Origin / Farm Location', originController, Icons.location_on),
            inputField('Production Date', productionDateController, Icons.date_range),

            DropdownButtonFormField<String>(
              value: selectedFarmingMethod,
              decoration: const InputDecoration(
                labelText: 'Farming Method',
                prefixIcon: Icon(Icons.agriculture),
                border: OutlineInputBorder(),
              ),
              items: farmingMethods.map((method) {
                return DropdownMenuItem(value: method, child: Text(method));
              }).toList(),
              onChanged: (value) => setState(() => selectedFarmingMethod = value!),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : saveChanges,
                icon: const Icon(Icons.save),
                label: Text(isLoading ? 'Saving...' : 'Save Changes'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}*/
