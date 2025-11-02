import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/user.dart';
import '../../services/employee_service.dart';

class AdminEmployeeManagement extends StatefulWidget {
  const AdminEmployeeManagement({super.key});

  @override
  State<AdminEmployeeManagement> createState() =>
      _AdminEmployeeManagementState();
}

class _AdminEmployeeManagementState extends State<AdminEmployeeManagement> {
  final _employeeService = EmployeeService();
  List<User> _employees = [];
  Map<String, String> _employeeDocIds = {}; // Map email -> docId
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    setState(() => _isLoading = true);
    try {
      final employeesMap = await _employeeService.loadEmployeesWithDocIds();
      _employeeDocIds = employeesMap.map((docId, user) => MapEntry(user.email, docId));
      setState(() {
        _employees = employeesMap.values.toList();
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading employees: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _refresh() async {
    await _loadEmployees();
  }

  Future<void> _showAddEmployeeDialog() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminAddEmployee()),
    );
    if (result == true && mounted) {
      await _refresh();
    }
  }

  Future<void> _showEditEmployeeDialog(User employee) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AdminAddEmployee(employee: employee)),
    );
    if (result == true && mounted) {
      await _refresh();
    }
  }

  Future<void> _deleteEmployee(User employee) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text(
          'Bạn có chắc muốn xóa nhân viên ${employee.displayName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      try {
        final docId = _employeeDocIds[employee.email];
        if (docId != null) {
          await _employeeService.deleteEmployee(docId);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('✅ Đã xóa nhân viên')),
            );
          }
        }
        await _refresh();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Lỗi xóa: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý nhân viên'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddEmployeeDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _employees.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có nhân viên nào',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: _employees.length,
                itemBuilder: (context, index) {
                  final employee = _employees[index];
                  return _buildEmployeeCard(employee);
                },
              ),
            ),
    );
  }

  Widget _buildEmployeeCard(User employee) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Icon(Icons.person, color: Colors.blue.shade700),
        ),
        title: Text(
          employee.displayName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(employee.email),
            const SizedBox(height: 4),
            Chip(
              label: Text(
                employee.role.name.toUpperCase(),
                style: const TextStyle(fontSize: 11),
              ),
              backgroundColor: employee.role == UserRole.admin
                  ? Colors.red.shade100
                  : Colors.blue.shade100,
              labelStyle: TextStyle(
                color: employee.role == UserRole.admin
                    ? Colors.red.shade700
                    : Colors.blue.shade700,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Sửa'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Xóa', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'edit') {
              _showEditEmployeeDialog(employee);
            } else if (value == 'delete') {
              _deleteEmployee(employee);
            }
          },
        ),
      ),
    );
  }
}

class AdminAddEmployee extends StatefulWidget {
  final User? employee;

  const AdminAddEmployee({super.key, this.employee});

  @override
  State<AdminAddEmployee> createState() => _AdminAddEmployeeState();
}

class _AdminAddEmployeeState extends State<AdminAddEmployee> {
  final _formKey = GlobalKey<FormState>();
  final _employeeService = EmployeeService();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole _selectedRole = UserRole.employee;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.employee != null) {
      _nameController.text = widget.employee!.displayName;
      _emailController.text = widget.employee!.email;
      _selectedRole = widget.employee!.role;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _saveEmployee() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (widget.employee == null) {
        // Add new employee
        final newEmployee = User(
          id: const Uuid().v4(),
          displayName: _nameController.text.trim(),
          email: _emailController.text.trim(),
          role: _selectedRole,
          password: _passwordController.text.trim(),
        );
        await _employeeService.addEmployee(newEmployee);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('✅ Đã thêm nhân viên')));
          Navigator.pop(context, true);
        }
      } else {
        // Update existing - use original email to find the document
        final result = await _employeeService.findEmployeeByEmail(widget.employee!.email);
        if (result != null) {
          // Keep the original password if password field is empty
          final updatedEmployee = User(
            id: widget.employee!.id,
            displayName: _nameController.text.trim(),
            email: _emailController.text.trim(),
            role: _selectedRole,
            password: _passwordController.text.trim().isEmpty 
                ? result.value.password 
                : _passwordController.text.trim(),
          );
          await _employeeService.updateEmployee(result.key, updatedEmployee);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('✅ Đã cập nhật nhân viên')),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('❌ Không tìm thấy nhân viên để cập nhật')),
            );
          }
        }
        if (mounted) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('❌ Lỗi: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.employee == null ? 'Thêm nhân viên' : 'Sửa nhân viên',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Tên nhân viên',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập tên';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              enabled: widget.employee == null, // Disable when editing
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
            TextFormField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: widget.employee == null ? 'Mật khẩu' : 'Mật khẩu mới (để trống nếu giữ nguyên)',
                prefixIcon: const Icon(Icons.lock),
                border: const OutlineInputBorder(),
                helperText: widget.employee == null ? null : 'Để trống để giữ nguyên mật khẩu hiện tại',
              ),
              obscureText: true,
              validator: (value) {
                if (widget.employee == null && (value == null || value.length < 6)) {
                  return 'Mật khẩu phải có ít nhất 6 ký tự';
                }
                if (widget.employee != null && value != null && value.isNotEmpty && value.length < 6) {
                  return 'Mật khẩu phải có ít nhất 6 ký tự';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<UserRole>(
              value: _selectedRole,
              decoration: const InputDecoration(
                labelText: 'Vai trò',
                prefixIcon: Icon(Icons.badge),
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: UserRole.employee,
                  child: Text('Nhân viên'),
                ),
                DropdownMenuItem(
                  value: UserRole.admin,
                  child: Text('Quản trị viên'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedRole = value);
                }
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveEmployee,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Lưu', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
