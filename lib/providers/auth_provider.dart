import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthProviderKind { guest, email, google }

class AuthState {
  final bool isSignedIn;
  final String? uid;
  final String? email;
  final String? displayName;
  final AuthProviderKind provider;
  final bool firebaseConfigured;
  final bool isBusy;
  final String? errorMessage;
  final DateTime? lastSyncedAt;

  const AuthState({
    this.isSignedIn = false,
    this.uid,
    this.email,
    this.displayName,
    this.provider = AuthProviderKind.guest,
    this.firebaseConfigured = false,
    this.isBusy = false,
    this.errorMessage,
    this.lastSyncedAt,
  });

  AuthState copyWith({
    bool? isSignedIn,
    String? uid,
    bool clearUid = false,
    String? email,
    bool clearEmail = false,
    String? displayName,
    bool clearDisplayName = false,
    AuthProviderKind? provider,
    bool? firebaseConfigured,
    bool? isBusy,
    String? errorMessage,
    bool clearError = false,
    DateTime? lastSyncedAt,
  }) {
    return AuthState(
      isSignedIn: isSignedIn ?? this.isSignedIn,
      uid: clearUid ? null : (uid ?? this.uid),
      email: clearEmail ? null : (email ?? this.email),
      displayName: clearDisplayName ? null : (displayName ?? this.displayName),
      provider: provider ?? this.provider,
      firebaseConfigured: firebaseConfigured ?? this.firebaseConfigured,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  StreamSubscription<User?>? _authSub;

  AuthNotifier()
      : super(
          AuthState(
            firebaseConfigured: Firebase.apps.isNotEmpty,
          ),
        ) {
    _bindFirebase();
  }

  void _bindFirebase() {
    if (Firebase.apps.isEmpty) return;
    final auth = FirebaseAuth.instance;
    _applyFirebaseUser(auth.currentUser);
    _authSub = auth.authStateChanges().listen(_applyFirebaseUser);
  }

  void _applyFirebaseUser(User? user) {
    if (user == null) {
      state = AuthState(
        firebaseConfigured: Firebase.apps.isNotEmpty,
      );
      return;
    }

    final isGoogle = user.providerData.any((p) => p.providerId == 'google.com');
    final fallbackName = (user.email ?? '').split('@').first;
    state = state.copyWith(
      isSignedIn: true,
      uid: user.uid,
      email: user.email,
      displayName: (user.displayName != null && user.displayName!.trim().isNotEmpty)
          ? user.displayName
          : (fallbackName.isNotEmpty ? fallbackName : 'Account'),
      provider: isGoogle ? AuthProviderKind.google : AuthProviderKind.email,
      firebaseConfigured: true,
      isBusy: false,
      clearError: true,
    );
  }

  void markSynced() {
    state = state.copyWith(lastSyncedAt: DateTime.now(), clearError: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<bool> signInWithEmail(String email, String password) async {
    if (Firebase.apps.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Firebase is not initialized on this platform.',
      );
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _applyFirebaseUser(cred.user);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: e.message ?? e.code,
      );
      return false;
    } catch (e) {
      state = state.copyWith(isBusy: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> createAccountWithEmail(String email, String password) async {
    if (Firebase.apps.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Firebase is not initialized on this platform.',
      );
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _applyFirebaseUser(cred.user);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: e.message ?? e.code,
      );
      return false;
    } catch (e) {
      state = state.copyWith(isBusy: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    if (Firebase.apps.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Firebase is not initialized on this platform.',
      );
      return false;
    }
    if (!kIsWeb) {
      state = state.copyWith(
        errorMessage: 'Use email sign-in or Google Sign-In in the web app.',
      );
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final cred =
          await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
      _applyFirebaseUser(cred.user);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: e.message ?? e.code,
      );
      return false;
    } catch (e) {
      state = state.copyWith(isBusy: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> signOut() async {
    if (Firebase.apps.isNotEmpty) {
      await FirebaseAuth.instance.signOut();
    }
    state = AuthState(
      firebaseConfigured: Firebase.apps.isNotEmpty,
    );
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
