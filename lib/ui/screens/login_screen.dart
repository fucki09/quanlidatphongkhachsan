import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../global.dart' as g;
import '../../models/user.dart';
import '../../services/employee_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole _selectedRole = UserRole.customer;
  final _employeeService = EmployeeService();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        // User canceled the sign-in
        setState(() => _isLoading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a credential from the Google access token
      final credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the credential
      final firebase_auth.UserCredential userCredential = await firebase_auth
          .FirebaseAuth
          .instance
          .signInWithCredential(credential);

      // Get user data from Firebase
      final firebaseUser = userCredential.user;

      if (firebaseUser != null) {
        // Set global user
        g.currentUser = User(
          id: firebaseUser.uid,
          displayName: firebaseUser.displayName ?? 'Khách hàng',
          email: firebaseUser.email ?? '',
          photoUrl: firebaseUser.photoURL,
          role: UserRole.customer,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Đăng nhập Google thành công!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/main', (route) => false);
        }
      }
    } catch (e) {
      print('Error signing in with Google: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Lỗi đăng nhập Google: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Check role
      if (_selectedRole == UserRole.customer) {
        // Customer can login freely
        final user = User(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          displayName: 'Khách hàng',
          email: _emailController.text.trim(),
          photoUrl: null,
          role: UserRole.customer,
        );
        g.currentUser = user;
      } else if (_selectedRole == UserRole.employee) {
        // Employee must exist in Firestore
        final employees = await _employeeService.loadEmployees();
        final employee = employees.firstWhere(
          (e) => e.email == _emailController.text.trim(),
          orElse: () =>
              User(id: '', displayName: '', email: '', role: UserRole.customer),
        );

        if (employee.id.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('❌ Email này chưa được đăng ký trong hệ thống'),
                backgroundColor: Colors.red,
              ),
            );
          }
          setState(() => _isLoading = false);
          return;
        }

        // Check password
        if (employee.password != _passwordController.text.trim()) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('❌ Mật khẩu không đúng'),
                backgroundColor: Colors.red,
              ),
            );
          }
          setState(() => _isLoading = false);
          return;
        }

        g.currentUser = employee;
      } else if (_selectedRole == UserRole.admin) {
        // Admin can login freely (for demo)
        final user = User(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          displayName: 'Admin User',
          email: _emailController.text.trim(),
          photoUrl: null,
          role: UserRole.admin,
        );
        g.currentUser = user;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đăng nhập thành công với quyền: ${_getRoleName(_selectedRole)}!',
            ),
            backgroundColor: Colors.green,
          ),
        );
        // Navigate to main screen and remove landing screen from stack
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil('/main', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Lỗi đăng nhập: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getRoleName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Quản trị viên';
      case UserRole.employee:
        return 'Nhân viên';
      case UserRole.customer:
        return 'Khách hàng';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng nhập')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person, size: 80, color: Color(0xFF0A64EB)),
              const SizedBox(height: 32),
              const Text(
                'Đăng nhập để tiếp tục',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập email';
                  }
                  if (!value.contains('@')) {
                    return 'Email không hợp lệ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              if (_selectedRole == UserRole.employee ||
                  _selectedRole == UserRole.admin)
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Mật khẩu',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vui lòng nhập mật khẩu';
                    }
                    return null;
                  },
                ),
              if (_selectedRole == UserRole.employee ||
                  _selectedRole == UserRole.admin)
                const SizedBox(height: 16),
              DropdownButtonFormField<UserRole>(
                initialValue: _selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Chọn quyền truy cập',
                  prefixIcon: Icon(Icons.admin_panel_settings_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: UserRole.customer,
                    child: Row(
                      children: [
                        Icon(Icons.person, size: 20),
                        SizedBox(width: 8),
                        Text('Khách hàng'),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: UserRole.employee,
                    child: Row(
                      children: [
                        Icon(Icons.badge, size: 20),
                        SizedBox(width: 8),
                        Text('Nhân viên'),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: UserRole.admin,
                    child: Row(
                      children: [
                        Icon(Icons.shield, size: 20),
                        SizedBox(width: 8),
                        Text('Quản trị viên'),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedRole = value);
                  }
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _signIn,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Đăng nhập', style: TextStyle(fontSize: 16)),
                ),
              ),
              // Google Sign-In button (only for customers)
              if (_selectedRole == UserRole.customer) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _signInWithGoogle,
                    icon: Image.asset(
                      'assets/google-logo.png',
                      width: 20,
                      height: 20,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.login, size: 18);
                      },
                    ),
                    label: const Text('Đăng nhập với Google'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      foregroundColor: Colors.black87,
                      side: const BorderSide(color: Colors.grey),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                'Hoặc đăng nhập nhanh:',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _quickLogin(UserRole.employee),
                      icon: const Icon(Icons.badge, size: 18),
                      label: const Text('NV'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _quickLogin(UserRole.admin),
                      icon: const Icon(Icons.shield, size: 18),
                      label: const Text('AD'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _quickLogin(UserRole role) async {
    try {
      if (role == UserRole.employee) {
        // Employee must login through form
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vui lòng đăng nhập bằng email đã được cấp'),
            backgroundColor: Colors.orange,
          ),
        );
        // Switch to employee role
        setState(() => _selectedRole = UserRole.employee);
        return;
      }

      final user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        displayName: role == UserRole.admin ? 'Admin User' : 'Khách hàng',
        email: '${role.name}@example.com',
        photoUrl: null,
        role: role,
      );

      g.currentUser = user;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đăng nhập thành công - ${_getRoleName(role)}!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil('/main', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
