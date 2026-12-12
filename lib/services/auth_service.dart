
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import 'database_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseService _database = DatabaseService();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signUp(
      String name,
      String email,
      String password,
      ) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('Account creation failed.');
    }

    await user.updateDisplayName(name.trim());

    await _database.saveUser(
      UserModel(
        uid: user.uid,
        name: name.trim(),
        email: email.trim(),
        role: 'student',
        createdAt: DateTime.now(),
      ),
    );

    return credential;
  }

  Future<UserCredential> signIn(
      String email,
      String password,
      ) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    return credential;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> updateName(String name) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User not logged in.');
    }

    await user.updateDisplayName(name.trim());

    await _database.updateUserProfile(
      uid: user.uid,
      name: name.trim(),
    );
  }

  Future<void> updatePhoto(String photoUrl) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User not logged in.');
    }

    await _database.updateUserProfile(
      uid: user.uid,
      photoUrl: photoUrl,
    );
  }
}
