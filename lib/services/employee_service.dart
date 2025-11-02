import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class EmployeeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Load tất cả employees từ Firestore
  Future<List<User>> loadEmployees() async {
    try {
      final snapshot = await _firestore.collection('employees').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return User.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error loading employees from Firestore: $e');
      return [];
    }
  }

  // Load employees với document IDs
  Future<Map<String, User>> loadEmployeesWithDocIds() async {
    try {
      final snapshot = await _firestore.collection('employees').get();
      final Map<String, User> result = {};
      for (var doc in snapshot.docs) {
        result[doc.id] = User.fromMap(doc.data());
      }
      return result;
    } catch (e) {
      print('Error loading employees with docIds: $e');
      return {};
    }
  }

  // Tìm employee theo email và trả về document ID
  Future<MapEntry<String, User>?> findEmployeeByEmail(String email) async {
    try {
      final snapshot = await _firestore
          .collection('employees')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        return MapEntry(doc.id, User.fromMap(doc.data()));
      }
      return null;
    } catch (e) {
      print('Error finding employee by email: $e');
      return null;
    }
  }

  // Lấy employee theo ID
  Future<User?> getEmployeeById(String employeeId) async {
    try {
      final doc = await _firestore
          .collection('employees')
          .doc(employeeId)
          .get();
      if (doc.exists) {
        return User.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Error getting employee: $e');
      return null;
    }
  }

  // Thêm employee mới
  Future<String?> addEmployee(User employee) async {
    try {
      final docRef = await _firestore
          .collection('employees')
          .add(employee.toMap());
      print('✅ Đã thêm employee vào Firestore với ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Lỗi thêm employee: $e');
      rethrow;
    }
  }

  // Cập nhật employee
  Future<void> updateEmployee(String employeeDocId, User employee) async {
    try {
      await _firestore
          .collection('employees')
          .doc(employeeDocId)
          .update(employee.toMap());
      print('✅ Đã cập nhật employee: $employeeDocId');
    } catch (e) {
      print('❌ Lỗi cập nhật employee: $e');
      rethrow;
    }
  }

  // Xóa employee
  Future<void> deleteEmployee(String employeeDocId) async {
    try {
      await _firestore.collection('employees').doc(employeeDocId).delete();
      print('✅ Đã xóa employee: $employeeDocId');
    } catch (e) {
      print('❌ Lỗi xóa employee: $e');
      rethrow;
    }
  }
}
