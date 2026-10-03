import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  final String selectedRole;

  const RegisterScreen({super.key, required this.selectedRole});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final licenseController = TextEditingController();
  final locationController = TextEditingController();
  final contactController = TextEditingController();

  bool isLoading = false;

  String get licenseLabel {
    if (widget.selectedRole == 'Producer') {
      return 'Farm License Number';
    } else if (widget.selectedRole == 'Laboratory') {
      return 'Lab Accreditation Number';
    }
    return 'License Number';
  }

  String get locationLabel {
    if (widget.selectedRole == 'Producer') {
      return 'Farm Location';
    } else if (widget.selectedRole == 'Laboratory') {
      return 'Lab Location';
    }
    return 'Location';
  }

  Future<void> registerUser() async {
    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty ||
        licenseController.text.isEmpty ||
        locationController.text.isEmpty ||
        contactController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    setState(() => isLoading = true);

    try {
      AuthService auth = AuthService();

      bool success = await auth.register(
        name: nameController.text,
        email: emailController.text,
        password: passwordController.text,
        role: widget.selectedRole,
        licenseNumber: licenseController.text,
        location: locationController.text,
        contact: contactController.text,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration submitted. Wait for admin approval.'),
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Widget inputField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    bool isPassword = false,
    String? hintText,
    String? helperText,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        obscureText: isPassword,keyboardType: label == 'Email Address'
          ? TextInputType.emailAddress
          : label == 'Contact Number'
              ? TextInputType.phone
              : TextInputType.text,
        decoration: InputDecoration(labelText: label,  hintText: hintText, helperText: helperText,prefixIcon: Icon(icon)),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    licenseController.dispose();
    locationController.dispose();
    contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isProducerOrLab =
        widget.selectedRole == 'Producer' ||
        widget.selectedRole == 'Laboratory';

    return Scaffold(
      appBar: AppBar(title: Text('${widget.selectedRole} Registration')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),

            CircleAvatar(
              radius: 44,
              backgroundColor: Colors.green.shade50,
              child: const Icon(
                Icons.verified_user,
                size: 52,
                color: Colors.green,
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'License Based Registration',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              'Register as ${widget.selectedRole}. Your account will be approved by Admin.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 28),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    inputField(
                      label: 'Full Name',
                      icon: Icons.person,
                      controller: nameController,
                    ),

                    inputField(
                      label: 'Email Address',
                      icon: Icons.email,
                      controller: emailController,
                      hintText: 'example@gmail.com',
                      helperText: 'Enter a valid email address',
                    ),

                    inputField(
                      label: 'Password',
                      icon: Icons.lock,
                      controller: passwordController,
                      isPassword: true,
                    ),

                    if (isProducerOrLab)
                      inputField(
                        label: licenseLabel,
                        icon: Icons.badge,
                        controller: licenseController,
                      ),

                    if (isProducerOrLab)
                      inputField(
                        label: locationLabel,
                        icon: Icons.location_on,
                        controller: locationController,
                      ),

                    if (isProducerOrLab)
                      inputField(
                        label: 'Contact Number',
                        icon: Icons.phone,
                        controller: contactController,
                        hintText: '03001234567',
                        helperText: 'Format: 03001234567 or +923001234567',
                      ),

                    const SizedBox(height: 8),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : registerUser,
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Submit for Approval',
                                style: TextStyle(fontSize: 18),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
