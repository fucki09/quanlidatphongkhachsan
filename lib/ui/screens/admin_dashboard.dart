import 'package:flutter/material.dart';
import '../../global.dart' as g;
import 'admin_hotel_management.dart';
import 'admin_reports.dart';
import 'admin_employee_management.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = g.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Welcome card
          Card(
            margin: const EdgeInsets.only(bottom: 16),
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.shield,
                        color: theme.colorScheme.primary,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Xin chào ${user?.displayName}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text('Quản trị viên'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Quick actions
          Text(
            'Chức năng quản lý',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Manage Hotels
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(Icons.hotel, color: theme.colorScheme.primary),
              ),
              title: const Text('Quản lý khách sạn'),
              subtitle: const Text('Thêm, sửa, xóa khách sạn'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminHotelManagement(),
                  ),
                );
              },
            ),
          ),

          // Manage Employees
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(Icons.people, color: theme.colorScheme.primary),
              ),
              title: const Text('Quản lý nhân viên'),
              subtitle: const Text('Tạo tài khoản, thêm nhân viên'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminEmployeeManagement(),
                  ),
                );
              },
            ),
          ),

          // Reports
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(Icons.analytics, color: theme.colorScheme.primary),
              ),
              title: const Text('Báo cáo & Thống kê'),
              subtitle: const Text('Doanh thu, booking theo tháng'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminReports()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
