import 'package:flutter/material.dart';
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

class _AddProductScreenState
    extends State<AddProductScreen> {

  final productNameController =
      TextEditingController();

  final descriptionController =
      TextEditingController();

  final productionDateController =
      TextEditingController();

  bool isLoading = false;

  String selectedCategory = "Organic Farming";

  final List<String> categories = [

    "Organic Farming",

    "Natural Farming",

    "Hydroponic Farming",

    "Greenhouse Farming",

  ];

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
  if (productNameController.text.isEmpty ||
      productionDateController.text.isEmpty ||
      descriptionController.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Please fill all required fields."),
      ),
    );
    return;
  }

  // ===========================
  // DEBUG
  // ===========================
  debugPrint("========== USER DATA ==========");
  debugPrint(widget.userData.toString());

  debugPrint("Producer id: ${widget.userData["id"]}");
  debugPrint("Producer _id: ${widget.userData["_id"]}");

  final product = {
    "productName": productNameController.text,
    "category": selectedCategory,
    "producerID": widget.userData["producerID"], // We'll verify this
    "harvestDate": productionDateController.text,
    "description": descriptionController.text,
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
        content: Text("Product registered successfully."),
      ),
    );

    Navigator.pop(context);
  } catch (e) {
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

      IconData icon,

      {

        bool readOnly = false,

        VoidCallback? onTap,

      }

      ) {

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

            borderRadius:
            BorderRadius.circular(12),

          ),

        ),

      ),

    );

  }

  @override
  void dispose() {

    productNameController.dispose();

    descriptionController.dispose();

    productionDateController.dispose();

    super.dispose();

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text(
            "Register Product"),

      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(24),

        child: Card(

          elevation: 4,

          shape: RoundedRectangleBorder(

            borderRadius:
            BorderRadius.circular(16),

          ),

          child: Padding(

            padding:
            const EdgeInsets.all(20),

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

                    fontWeight:
                    FontWeight.bold,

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

                  padding:
                  const EdgeInsets.only(
                      bottom: 20),

                  child:
                  DropdownButtonFormField<String>(

                    value: selectedCategory,

                    decoration: InputDecoration(

                      labelText: "Category",

                      prefixIcon:
                      const Icon(
                          Icons.category),

                      border:
                      OutlineInputBorder(

                        borderRadius:
                        BorderRadius.circular(
                            12),

                      ),

                    ),

                    items: categories
                        .map((category) {

                      return DropdownMenuItem(

                        value: category,

                        child: Text(category),

                      );

                    }).toList(),

                    onChanged: (value) {

                      setState(() {

                        selectedCategory =
                            value!;

                      });

                    },

                  ),

                ),

                SizedBox(

                  width: double.infinity,

                  height: 50,

                  child:
                  ElevatedButton.icon(

                    onPressed:
                    isLoading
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

                        : const Icon(
                        Icons.add),

                    label: Text(

                      isLoading

                          ? "Submitting..."

                          : "Register Product",

                      style:
                      const TextStyle(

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