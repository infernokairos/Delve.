import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../firebase_options.dart';

class AuthState {
  final bool isSignedIn;
  final bool isInitializing;
  final String? uid;
  final String? email;
  final String? displayName;
  final bool firebaseConfigured;
  final bool isBusy;
  final String? errorMessage;
  final DateTime? lastSyncedAt;

  const AuthState({
    this.isSignedIn = false,
    this.isInitializing = false,
    this.uid,
    this.email,
    this.displayName,
    this.firebaseConfigured = false,
    this.isBusy = false,
    this.errorMessage,
    this.lastSyncedAt,
  });

  bool get canEnterApp => isSignedIn;

  AuthState copyWith({
    bool? isSignedIn,
    bool? isInitializing,
    String? uid,
    bool clearUid = false,
    String? email,
    bool clearEmail = false,
    String? displayName,
    bool clearDisplayName = false,
    bool? firebaseConfigured,
    bool? isBusy,
    String? errorMessage,
    bool clearError = false,
    DateTime? lastSyncedAt,
  }) {
    return AuthState(
      isSignedIn: isSignedIn ?? this.isSignedIn,
      isInitializing: isInitializing ?? this.isInitializing,
      uid: clearUid ? null : (uid ?? this.uid),
      email: clearEmail ? null : (email ?? this.email),
      displayName: clearDisplayName ? null : (displayName ?? this.displayName),
      firebaseConfigured: firebaseConfigured ?? this.firebaseConfigured,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  StreamSubscription<User?>? _authSub;

  AuthNotifier([AuthState? initial])
      : super(
          initial ??
              AuthState(
                firebaseConfigured: Firebase.apps.isNotEmpty,
                isInitializing: Firebase.apps.isNotEmpty,
              ),
        ) {
    if (initial == null) {
      _bindFirebase();
    }
  }

  void _bindFirebase() {
    if (Firebase.apps.isEmpty) return;
    final auth = FirebaseAuth.instance;
    if (auth.currentUser != null) {
      _applyFirebaseUser(auth.currentUser);
    }
    _authSub = auth.authStateChanges().listen(_applyFirebaseUser);
  }

  void _applyFirebaseUser(User? user) {
    if (user == null) {
      state = AuthState(
        firebaseConfigured: Firebase.apps.isNotEmpty,
      );
      return;
    }

    final fallbackName = (user.email ?? '').split('@').first;
    state = state.copyWith(
      isSignedIn: true,
      isInitializing: false,
      uid: user.uid,
      email: user.email,
      displayName:
          (user.displayName != null && user.displayName!.trim().isNotEmpty)
              ? user.displayName
              : (fallbackName.isNotEmpty ? fallbackName : 'Account'),
      firebaseConfigured: true,
      isBusy: false,
      clearError: true,
    );
  }

  String _friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'operation-not-allowed':
        return 'Enable Google sign-in in Firebase Console (superwave-delve).';
      case 'popup-blocked':
        return 'Sign-in popup was blocked by your browser.';
      case 'popup-closed-by-user':
        return 'Sign-in popup closed before finishing.';
      case 'unauthorized-domain':
        return 'Add this domain to Firebase Authorized domains.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return e.message ?? 'Google sign-in failed (${e.code}).';
    }
  }

  void markSynced() {
    state = state.copyWith(lastSyncedAt: DateTime.now(), clearError: true);
  }

  Future<bool> signInWithGoogle() async {
    if (!kIsWeb) {
      state = state.copyWith(
        errorMessage: 'Google sign-in is configured for web.',
      );
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      final cred =
          await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
      _applyFirebaseUser(cred.user);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: _friendlyError(e),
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
