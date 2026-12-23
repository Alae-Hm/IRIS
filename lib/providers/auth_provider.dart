import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/movie_catalog.dart';
import '../models/user_preferences.dart';

class UserAuthException implements Exception {
  final String message;

  const UserAuthException(this.message);

  @override
  String toString() => message;
}

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this.firebaseAvailable}) {
    if (firebaseAvailable) {
      _auth = FirebaseAuth.instance;
      _firestore = FirebaseFirestore.instance;
      unawaited(_restoreSession());
    } else {
      _chargement = false;
    }
  }

  final bool firebaseAvailable;
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  User? _user;
  bool _chargement = true;
  String _nom = '';
  String _email = '';
  String? _errorMessage;
  List<String> _genres = [];

  bool get estConnecte => _user != null;
  bool get isSignedIn => estConnecte;
  bool get chargement => _chargement;
  bool get isLoading => _chargement;
  String get nom => _nom;
  String get displayName => _nom;
  String get email => _email;
  String? get uid => _user?.uid;
  String? get photoUrl => _user?.photoURL;
  List<String> get genres => List.unmodifiable(_genres);
  List<String> get preferredGenres => genres;
  String? get errorMessage => _errorMessage;

  Future<void> _restoreSession() async {
    try {
      await _auth!.setLanguageCode('fr');
      final user = _auth!.currentUser ?? await _auth!.authStateChanges().first;
      await _loadProfile(user);
    } on FirebaseAuthException catch (error, stackTrace) {
      debugPrint('Firebase session restore failed: $error\n$stackTrace');
      _errorMessage = _authErrorMessage(error);
    } on Exception catch (error, stackTrace) {
      debugPrint('Firebase session restore failed: $error\n$stackTrace');
      _errorMessage =
          'La session n’a pas pu être vérifiée. Vous pouvez continuer en '
          'mode invité.';
    } finally {
      _chargement = false;
      notifyListeners();
    }
  }

  Future<void> chargerUtilisateur() async {
    await _loadProfile(_auth?.currentUser);
    notifyListeners();
  }

  Future<void> _loadProfile(User? user) async {
    _user = user;
    _nom = user?.displayName ?? '';
    _email = user?.email ?? '';
    _genres = [];
    _errorMessage = null;
    if (user == null) return;

    try {
      var snapshot = await _firestore!
          .collection('utilisateurs')
          .doc(user.uid)
          .get();
      if (!snapshot.exists) {
        snapshot = await _firestore!.collection('users').doc(user.uid).get();
      }

      final data = snapshot.data();
      if (data == null) return;
      final storedName = data['nom'] ?? data['name'];
      if (storedName is String && storedName.isNotEmpty) {
        _nom = storedName;
      }
      final storedGenres = data['genres'];
      if (storedGenres is List) {
        _genres = storedGenres
            .whereType<String>()
            .where(MovieCatalog.allGenres.contains)
            .toSet()
            .take(UserPreferences.requiredGenreCount)
            .toList();
      }
    } on FirebaseException catch (error, stackTrace) {
      debugPrint('Firebase profile load failed: $error\n$stackTrace');
      _errorMessage =
          'Compte connecté, mais les préférences cloud sont indisponibles.';
    }
  }

  Future<void> connexion(String email, String motDePasse) async {
    _ensureFirebaseAvailable();
    _beginRequest();
    try {
      final result = await _auth!.signInWithEmailAndPassword(
        email: email.trim(),
        password: motDePasse,
      );
      await _loadProfile(result.user);
    } on FirebaseAuthException catch (error) {
      _errorMessage = _authErrorMessage(error);
      rethrow;
    } on FirebaseException catch (error) {
      _errorMessage = 'Connexion impossible pour le moment. Réessayez.';
      debugPrint('Firebase sign-in failed: $error');
      throw UserAuthException(_errorMessage!);
    } finally {
      _endRequest();
    }
  }

  Future<void> signIn(String email, String password) async {
    try {
      await connexion(email, password);
    } on FirebaseAuthException catch (error) {
      throw UserAuthException(_authErrorMessage(error));
    }
  }

  Future<void> inscription(String nom, String email, String motDePasse) async {
    _ensureFirebaseAvailable();
    _beginRequest();
    try {
      final result = await _auth!.createUserWithEmailAndPassword(
        email: email.trim(),
        password: motDePasse,
      );
      final user = result.user;
      if (user == null) {
        throw const UserAuthException(
          'Le compte a été créé sans session utilisateur.',
        );
      }

      _user = user;
      _nom = nom.trim();
      _email = user.email ?? email.trim();
      _genres = [];
      await user.updateDisplayName(_nom);
      await _firestore!.collection('utilisateurs').doc(user.uid).set({
        'nom': _nom,
        'email': _email,
        'genres': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
      });
      _errorMessage = null;
    } on FirebaseAuthException catch (error) {
      _user = _auth!.currentUser;
      _errorMessage = _authErrorMessage(error);
      rethrow;
    } on FirebaseException catch (error) {
      _errorMessage =
          'Le compte existe, mais son profil Firestore n’a pas été '
          'enregistré. Vérifiez la configuration du service.';
      debugPrint('Firebase profile creation failed: $error');
      throw UserAuthException(_errorMessage!);
    } finally {
      _endRequest();
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      await inscription(name, email, password);
    } on FirebaseAuthException catch (error) {
      throw UserAuthException(_authErrorMessage(error));
    }
  }

  Future<void> enregistrerGenres(List<String> genres) async {
    final selected = genres.toSet();
    if (selected.length != UserPreferences.requiredGenreCount ||
        !selected.every(MovieCatalog.allGenres.contains)) {
      throw const UserAuthException('Choisissez exactement trois genres.');
    }

    final user = _user;
    if (user == null) {
      _genres = selected.toList();
      notifyListeners();
      return;
    }

    _beginRequest();
    try {
      await _firestore!.collection('utilisateurs').doc(user.uid).set({
        'genres': selected.toList()..sort(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      _genres = selected.toList()..sort();
      _errorMessage = null;
    } on FirebaseException catch (error) {
      _errorMessage =
          'Vos genres n’ont pas pu être enregistrés dans le compte.';
      debugPrint('Firebase genre sync failed: $error');
      throw UserAuthException(_errorMessage!);
    } finally {
      _endRequest();
    }
  }

  Future<void> savePreferredGenres(Set<String> genres) =>
      enregistrerGenres(genres.toList());

  Future<void> motDePasseOublie(String email) async {
    _ensureFirebaseAvailable();
    _beginRequest();
    try {
      await _auth!.setLanguageCode('fr');
      await _auth!.sendPasswordResetEmail(email: email.trim());
      _errorMessage = null;
    } on FirebaseAuthException catch (error) {
      _errorMessage = _authErrorMessage(error);
      rethrow;
    } finally {
      _endRequest();
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await motDePasseOublie(email);
    } on FirebaseAuthException catch (error) {
      throw UserAuthException(_authErrorMessage(error));
    }
  }

  Future<void> deconnexion() async {
    _ensureFirebaseAvailable();
    _beginRequest();
    try {
      await _auth!.signOut();
      _user = null;
      _nom = '';
      _email = '';
      _genres = [];
      _errorMessage = null;
    } on FirebaseAuthException catch (error) {
      _errorMessage = 'Déconnexion impossible pour le moment.';
      debugPrint('Firebase sign-out failed: $error');
      throw UserAuthException(_errorMessage!);
    } finally {
      _endRequest();
    }
  }

  Future<void> signOut() => deconnexion();

  void _ensureFirebaseAvailable() {
    if (!firebaseAvailable) {
      throw const UserAuthException(
        'Les comptes ne sont pas configurés sur cet appareil.',
      );
    }
  }

  void _beginRequest() {
    _chargement = true;
    _errorMessage = null;
    notifyListeners();
  }

  void _endRequest() {
    _chargement = false;
    notifyListeners();
  }

  String _authErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Cette adresse e-mail possède déjà un compte.';
      case 'invalid-email':
        return 'Saisissez une adresse e-mail valide.';
      case 'weak-password':
        return 'Choisissez un mot de passe plus sûr.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Adresse e-mail ou mot de passe incorrect.';
      case 'network-request-failed':
        return 'Vérifiez votre connexion Internet et réessayez.';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez un peu plus tard.';
      default:
        return 'Une erreur de compte est survenue. Réessayez.';
    }
  }
}
