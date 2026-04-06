import 'package:flutter/material.dart';
import '../../providers/auth_provider.dart';
import '../../constants/app_routes.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'driver';
  bool _isLoading = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                textCapitalization: TextCapitalization.words,
                validator: (v) => v!.isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v!.isEmpty) return 'Enter email';
                  // Basic email validation
                  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(v)) return 'Invalid email format';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (v) => v!.length < 6 ? 'Minimum 6 characters' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedRole,
                decoration: const InputDecoration(labelText: 'Role'),
                items: [
                  const DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  const DropdownMenuItem(value: 'driver', child: Text('Driver')),
                  const DropdownMenuItem(value: 'staff', child: Text('Staff')),
                  const DropdownMenuItem(value: 'customer', child: Text('Customer')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedRole = value;
                    });
                  }
                },
              ),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                  ),
                ),
              const SizedBox(height: 32),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      key: const ValueKey('register_button'),
                      onPressed: _handleRegister,
                      child: const Text('Register'),
                    ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.of(context).pushReplacementNamed(AppRoutes.login),
                child: const Text('Already have an account? Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

   Future<void> _handleRegister() async {
     if (!context.mounted) return;

     if (!_formKey.currentState!.validate()) {
       setState(() => _errorMessage = 'Please fill all fields correctly');
       return;
     }

     setState(() {
       _isLoading = true;
       _errorMessage = null;
     });

     try {
       print('Registration attempt: email=${_emailController.text.trim()}, role=$_selectedRole');
       final authProvider = context.read<AuthProvider>();
       final success = await authProvider.signUp(
         email: _emailController.text.trim(),
         password: _passwordController.text,
         name: _nameController.text.trim(),
         role: _selectedRole,
       );

       if (!mounted) return;

       print('Registration result: success=$success');
       if (success) {
         ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(
             content: Text('Registration successful! Please check your email to verify your account.'),
             backgroundColor: Colors.green,
           ),
         );
         // Navigate based on role - for now go to login since email verification may be needed
         Navigator.of(context).pushReplacementNamed(AppRoutes.login);
       } else {
         setState(() {
           _isLoading = false;
           _errorMessage = 'Registration failed. Please try again.';
         });
       }
     } catch (e) {
       if (!mounted) return;

       print('Registration exception: $e');
       setState(() {
         _isLoading = false;
         _errorMessage = e.toString();
       });
     }
   }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
