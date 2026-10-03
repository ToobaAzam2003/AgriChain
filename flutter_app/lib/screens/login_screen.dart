import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'register_screen.dart';
import 'producer_dashboard.dart';
import 'admin_dashboard.dart';
import 'lab_dashboard.dart';

class LoginScreen extends StatefulWidget {
  final String selectedRole;

  const LoginScreen({super.key, required this.selectedRole});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  Future<void> loginUser() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      AuthService auth = AuthService();

      final userData = await auth.login(
        email: emailController.text,
        password: passwordController.text,
        role: widget.selectedRole,
      );

      if (userData.isNotEmpty) {
        switch (widget.selectedRole) {
          case 'Producer':
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => ProducerDashboard(userData: userData),
              ),
            );
            break;

          case 'Admin':
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AdminDashboard()),
            );
            break;

          case 'Laboratory':
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => LabDashboard(userData: userData),
              ),
            );
            break;
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Widget inputField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    bool isPassword = false,
    String? hintText,
    String? helperText, 
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: label == 'Email Address'
        ? TextInputType.emailAddress
        : TextInputType.text,
      decoration: InputDecoration(labelText: label, hintText: hintText, helperText: helperText, prefixIcon: Icon(icon)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 70),

            CircleAvatar(
              radius: 48,
              backgroundColor: Colors.green.shade50,
              child: const Icon(Icons.eco, size: 58, color: Colors.green),
            ),

            const SizedBox(height: 20),

            const Text(
              'AgriChain',
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(
              '${widget.selectedRole} Login',
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),

            const SizedBox(height: 34),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    inputField(
                      label: 'Email Address',
                      icon: Icons.email,
                      controller: emailController,
                      hintText: 'example@gmail.com',
                      helperText: 'Enter the email used during registration',
                    ),

                    const SizedBox(height: 18),

                    inputField(
                      label: 'Password',
                      icon: Icons.lock,
                      controller: passwordController,
                      isPassword: true,
                    ),

                    const SizedBox(height: 26),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : loginUser,
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Login',
                                style: TextStyle(fontSize: 18),
                              ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    TextButton(
                      onPressed: () {
                        if (widget.selectedRole == 'Admin') {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Admin account is created by system owner only',
                              ),
                            ),
                          );
                          return;
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RegisterScreen(
                              selectedRole: widget.selectedRole,
                            ),
                          ),
                        );
                      },
                      child: const Text('Create new account'),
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
