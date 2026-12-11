import 'package:firebase_auth/firebase_auth.dart';

// Firebase Authentication: тіркелу, кіру, шығу, құпиясөзді қалпына келтіру
class AuthService {
  final _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  // Пайдаланушы кірді ме / шықты ма — өзгерістер ағыны
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}

// Firebase қате кодтарын қазақша хабарламаға айналдыру
String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'Email форматы қате';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email немесе құпиясөз қате';
      case 'email-already-in-use':
        return 'Бұл email бұрын тіркелген';
      case 'weak-password':
        return 'Құпиясөз тым әлсіз (кемінде 6 таңба)';
      case 'network-request-failed':
        return 'Интернет байланысы жоқ';
      case 'too-many-requests':
        return 'Әрекет тым көп. Біраздан кейін қайталаңыз';
      case 'user-disabled':
        return 'Бұл аккаунт бұғатталған';
      default:
        return 'Қате: ${error.message ?? error.code}';
    }
  }
  return 'Белгісіз қате орын алды';
}
