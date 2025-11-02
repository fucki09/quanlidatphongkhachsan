import 'package:flutter/material.dart';
import '../../global.dart' as g;
import 'home_screen.dart';
import 'bookings_list.dart';
import 'profile_screen.dart';
import 'admin_dashboard.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  List<Widget> get _pages {
    final user = g.currentUser;
    if (user == null) {
      return const [HomeScreen(), BookingsListScreen(), ProfileScreen()];
    }

    if (user.isAdmin) {
      return const [AdminDashboard(), ProfileScreen()];
    } else if (user.isEmployee) {
      return const [BookingsListScreen(), ProfileScreen()];
    } else {
      return const [HomeScreen(), BookingsListScreen(), ProfileScreen()];
    }
  }

  List<String> get _titles {
    final user = g.currentUser;
    if (user == null) {
      return const ['Trang chủ', 'Đặt phòng', 'Cá nhân'];
    }

    if (user.isAdmin) {
      return const ['Quản lý', 'Cá nhân'];
    } else if (user.isEmployee) {
      return const ['Đặt phòng', 'Cá nhân'];
    } else {
      return const ['Trang chủ', 'Đặt phòng', 'Cá nhân'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          _titles[_index],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_index],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) {
          if (i < _pages.length) {
            setState(() => _index = i);
          }
        },
        selectedItemColor: const Color(0xFF0A64EB),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
        items: _getBottomNavItems(),
      ),
    );
  }

  List<BottomNavigationBarItem> _getBottomNavItems() {
    final user = g.currentUser;

    if (user == null) {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
        BottomNavigationBarItem(
          icon: Icon(Icons.book_online_rounded),
          label: 'Bookings',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ];
    }

    if (user.isAdmin) {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_rounded),
          label: 'Quản lý',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Cá nhân',
        ),
      ];
    } else if (user.isEmployee) {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.book_online_rounded),
          label: 'Đặt phòng',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Cá nhân',
        ),
      ];
    } else {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
        BottomNavigationBarItem(
          icon: Icon(Icons.book_online_rounded),
          label: 'Bookings',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ];
    }
  }
}
