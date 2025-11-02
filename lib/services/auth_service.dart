import '../models/user.dart';
import '../global.dart' as g;

class AuthService {
  void setDemoUser() {
    final demo = User(
      id: 'demo',
      displayName: 'Demo User',
      email: 'demo@example.com',
      photoUrl: null,
    );
    g.currentUser = demo;
  }

  Future<void> signOut() async {
    g.currentUser = null;
  }
}
