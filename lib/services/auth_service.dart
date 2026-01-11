import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthResult {
  final bool success;
  final String message;
  final User? user;

  AuthResult({required this.success, required this.message, this.user});
}

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  //  CORRECTION : Ajout du Web Client ID
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
    // Remplacez par votre Web Client ID complet depuis Google Cloud Console
    serverClientId: '676744784753-rvqg0phnbi1mo4684bb8fgj6r8v7rafl.apps.googleusercontent.com',
  );
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _currentUser;

  AuthService() {
    _currentUser = _auth.currentUser;
    _auth.authStateChanges().listen((User? user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sauvegarder dans Firestore
  Future<void> _saveUserToFirestore(User user, String name) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name,
        'email': user.email ?? '',
        'photoURL': user.photoURL,
        'createdAt': FieldValue.serverTimestamp(),
        'provider': user.providerData.isNotEmpty ? user.providerData[0].providerId : 'password',
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Erreur Firestore: $e');
    }
  }

  // Mettre à jour la dernière connexion
  Future<void> _updateLastLogin(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Erreur mise à jour connexion: $e');
    }
  }

  // Inscription avec email/password
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        return AuthResult(
          success: false,
          message: 'Erreur lors de la création du compte',
        );
      }

      await user.updateDisplayName(name);
      await user.reload();
      
      await _saveUserToFirestore(user, name);

      return AuthResult(
        success: true,
        message: 'Compte créé avec succès !',
        user: user,
      );
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'weak-password':
          message = 'Le mot de passe est trop faible';
          break;
        case 'email-already-in-use':
          message = 'Cet email est déjà utilisé';
          break;
        case 'invalid-email':
          message = 'Email invalide';
          break;
        default:
          message = 'Erreur: ${e.message}';
      }
      return AuthResult(success: false, message: message);
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Erreur inattendue: $e',
      );
    } finally {
      notifyListeners();
    }
  }

  // Connexion avec email/password
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        await _updateLastLogin(userCredential.user!.uid);
      }

      return AuthResult(
        success: true,
        message: 'Connexion réussie !',
        user: userCredential.user,
      );
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'user-not-found':
          message = 'Aucun utilisateur trouvé avec cet email';
          break;
        case 'wrong-password':
          message = 'Mot de passe incorrect';
          break;
        case 'invalid-email':
          message = 'Email invalide';
          break;
        case 'user-disabled':
          message = 'Ce compte a été désactivé';
          break;
        case 'invalid-credential':
          message = 'Email ou mot de passe incorrect';
          break;
        default:
          message = 'Erreur de connexion: ${e.message}';
      }
      return AuthResult(success: false, message: message);
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Erreur inattendue: $e',
      );
    } finally {
      notifyListeners();
    }
  }

  // ✅ Connexion avec Google (CORRIGÉ)
  Future<AuthResult> signInWithGoogle() async {
    try {
      // Déconnexion préalable pour forcer le choix du compte
      await _googleSignIn.signOut();
      
      debugPrint('🔵 Début de la connexion Google...');
      
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        debugPrint('⚠️ Connexion Google annulée par l\'utilisateur');
        return AuthResult(
          success: false,
          message: 'Connexion Google annulée',
        );
      }

      debugPrint('✅ Utilisateur Google sélectionné: ${googleUser.email}');

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      debugPrint('🔑 Tokens récupérés - AccessToken: ${googleAuth.accessToken != null}, IdToken: ${googleAuth.idToken != null}');

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      debugPrint('🔐 Authentification avec Firebase...');
      
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        debugPrint('❌ Erreur: utilisateur null après authentification');
        return AuthResult(
          success: false,
          message: 'Erreur lors de la connexion avec Google',
        );
      }

      debugPrint('✅ Utilisateur Firebase authentifié: ${user.uid}');

      // Sauvegarder ou mettre à jour dans Firestore
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      
      if (!userDoc.exists) {
        await _saveUserToFirestore(user, user.displayName ?? 'Utilisateur');
        debugPrint('✅ Nouvel utilisateur sauvegardé dans Firestore');
      } else {
        await _updateLastLogin(user.uid);
        debugPrint('✅ Dernière connexion mise à jour');
      }

      return AuthResult(
        success: true,
        message: 'Connexion réussie avec Google !',
        user: user,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      return AuthResult(
        success: false,
        message: 'Erreur Firebase: ${e.message}',
      );
    } catch (e) {
      debugPrint('❌ Erreur inattendue: $e');
      return AuthResult(
        success: false,
        message: 'Erreur lors de la connexion Google: $e',
      );
    } finally {
      notifyListeners();
    }
  }

  // Déconnexion
  Future<AuthResult> logout() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      notifyListeners();
      return AuthResult(
        success: true,
        message: 'Déconnexion réussie',
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Erreur lors de la déconnexion: $e',
      );
    }
  }

  Future<AuthResult> signOut() => logout();

  // Réinitialisation du mot de passe
  Future<AuthResult> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return AuthResult(
        success: true,
        message: 'Email de réinitialisation envoyé',
      );
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'user-not-found':
          message = 'Aucun utilisateur trouvé avec cet email';
          break;
        case 'invalid-email':
          message = 'Email invalide';
          break;
        default:
          message = 'Erreur: ${e.message}';
      }
      return AuthResult(success: false, message: message);
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Erreur inattendue: $e',
      );
    }
  }

  // Récupérer les données utilisateur depuis Firestore
  Future<Map<String, dynamic>?> getUserData() async {
    try {
      if (_currentUser == null) return null;
      
      final doc = await _firestore.collection('users').doc(_currentUser!.uid).get();
      return doc.data();
    } catch (e) {
      debugPrint('Erreur lors de la récupération des données utilisateur: $e');
      return null;
    }
  }

  // Récupérer le nom de l'utilisateur
  Future<String> getUserName() async {
    try {
      final userData = await getUserData();
      return userData?['name'] ?? _currentUser?.displayName ?? 'Utilisateur';
    } catch (e) {
      return _currentUser?.displayName ?? 'Utilisateur';
    }
  }
}