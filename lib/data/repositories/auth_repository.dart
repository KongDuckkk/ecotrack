import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ecotrack/data/models/user_model.dart';
import 'package:ecotrack/core/constants/app_constants.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await cred.user!.updateDisplayName(displayName);
      final model = UserModel(
        id: cred.user!.uid, email: email, displayName: displayName,
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      );
      await _db.collection(AppConstants.usersCollection).doc(cred.user!.uid).set(model.toFirestore());
      return model;
    } on FirebaseAuthException catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel> signInWithEmail({required String email, required String password}) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      final doc = await _db.collection(AppConstants.usersCollection).doc(cred.user!.uid).get();
      if (!doc.exists) {
        final model = UserModel(
          id: cred.user!.uid, email: email,
          displayName: cred.user!.displayName ?? email.split('@').first,
          createdAt: DateTime.now(), updatedAt: DateTime.now(),
        );
        await _db.collection(AppConstants.usersCollection).doc(cred.user!.uid).set(model.toFirestore());
        return model;
      }
      return UserModel.fromFirestore(doc);
    } on FirebaseAuthException catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw Exception('Dang nhap Google bi huy');
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken, idToken: googleAuth.idToken,
      );
      final userCred = await _auth.signInWithCredential(credential);
      final user = userCred.user!;
      final doc = await _db.collection(AppConstants.usersCollection).doc(user.uid).get();
      if (!doc.exists) {
        final model = UserModel(
          id: user.uid, email: user.email ?? '',
          displayName: user.displayName ?? 'Nguoi dung', photoUrl: user.photoURL,
          createdAt: DateTime.now(), updatedAt: DateTime.now(),
        );
        await _db.collection(AppConstants.usersCollection).doc(user.uid).set(model.toFirestore());
        return model;
      }
      return UserModel.fromFirestore(doc);
    } on FirebaseAuthException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel?> getUserData(String uid) async {
    final doc = await _db.collection(AppConstants.usersCollection).doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  String _handleError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password': return 'Mat khau qua yeu (toi thieu 6 ky tu)';
      case 'email-already-in-use': return 'Email nay da duoc su dung';
      case 'user-not-found': return 'Khong tim thay tai khoan voi email nay';
      case 'wrong-password': return 'Mat khau khong dung';
      case 'invalid-email': return 'Email khong hop le';
      case 'too-many-requests': return 'Qua nhieu yeu cau. Vui long thu lai sau';
      case 'network-request-failed': return 'Loi ket noi mang';
      default: return 'Loi: ${e.message}';
    }
  }
}
