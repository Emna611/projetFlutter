import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/admin_service.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AdminService _adminService = AdminService();
  // final GoogleSignIn _googleSignIn = GoogleSignIn();

  // UID de l'admin créé dans Firebase Console
  static const String adminUid = 'Rp7ifx27uYadFsEqDafxXN8GCUP2';

  User? get user => _auth.currentUser;

  // Vérifier si l'utilisateur connecté est l'admin via son UID
  bool get isAdmin => user?.uid == adminUid;

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    notifyListeners();
  }

  // DÉSACTIVÉ - Google Sign-In nécessite une configuration web spécifique
  Future<void> signInWithGoogle() async {
    throw UnimplementedError('Google Sign-In est désactivé pour cette version');
    /*
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      if (userCredential.user != null) {
        final userDoc = _firestore.collection('users').doc(userCredential.user!.uid);
        final docSnapshot = await userDoc.get();
        if (!docSnapshot.exists) {
          await userDoc.set({
            'email': userCredential.user!.email,
            'name': userCredential.user!.displayName ?? 'Google User',
            'photoUrl': userCredential.user!.photoURL,
            'role': 'user',
            'createdAt': DateTime.now().toIso8601String(),
            'provider': 'google',
          });
        }
      }
      notifyListeners();
    } catch (e) {
      print('Error signing in with Google: $e');
      rethrow;
    }
    */
  }

  // DÉSACTIVÉ - Facebook Sign-In nécessite une configuration spécifique
  Future<void> signInWithFacebook() async {
    throw UnimplementedError('Facebook Sign-In est désactivé pour cette version');
    /*
    try {
      final LoginResult result = await FacebookAuth.instance.login();
      if (result.status == LoginStatus.success) {
        final AccessToken accessToken = result.accessToken!;
        final OAuthCredential credential = FacebookAuthProvider.credential(accessToken.tokenString);
        final userCredential = await _auth.signInWithCredential(credential);
        final userData = await FacebookAuth.instance.getUserData();
        if (userCredential.user != null) {
          final userDoc = _firestore.collection('users').doc(userCredential.user!.uid);
          final docSnapshot = await userDoc.get();
          if (!docSnapshot.exists) {
            await userDoc.set({
              'email': userCredential.user!.email ?? userData['email'] ?? '',
              'name': userCredential.user!.displayName ?? userData['name'] ?? 'Facebook User',
              'photoUrl': userCredential.user!.photoURL ?? userData['picture']?['data']?['url'],
              'role': 'user',
              'createdAt': DateTime.now().toIso8601String(),
              'provider': 'facebook',
            });
          }
        }
        notifyListeners();
      } else if (result.status == LoginStatus.cancelled) {
        throw Exception('Facebook login cancelled');
      } else {
        throw Exception('Facebook login failed: ${result.message}');
      }
    } catch (e) {
      print('Error signing in with Facebook: $e');
      rethrow;
    }
    */
  }

  Future<void> signInAsAdmin(String email, String password) async {
    // Connexion normale, puis vérifier si c'est l'admin
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    if (_auth.currentUser?.uid != adminUid) {
      await _auth.signOut();
      throw Exception('Accès refusé. Ce n\'est pas un compte administrateur.');
    }
    notifyListeners();
  }

  Future<void> register(String email, String password, String name) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    
    // Empêcher quelqu'un de devenir admin via l'inscription
    await _firestore.collection('users').doc(cred.user!.uid).set({
      'email': email,
      'name': name,
      'role': 'user', // Tous les nouveaux comptes sont des utilisateurs normaux
      'createdAt': DateTime.now().toIso8601String(),
      'provider': 'email',
    });
    await cred.user!.updateDisplayName(name);
    
    // Enregistrer l'activité
    await _adminService.addActivity(
      type: 'user',
      title: 'Nouvel utilisateur inscrit',
      subtitle: email,
    );
    
    notifyListeners();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _auth.signOut();
    // await _googleSignIn.signOut();
    // await FacebookAuth.instance.logOut();
    notifyListeners();
  }
}
