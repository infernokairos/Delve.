import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthProviderKind { guest, email, google }

class AuthState {
  final bool isSignedIn;
  final bool isGuestSession;
  final bool isInitializing;
  final String? uid;
  final String? email;
  final String? displayName;
  final AuthProviderKind provider;
  final bool firebaseConfigured;
  final bool isBusy;
  final String? errorMessage;
  final String? infoMessage;
  final DateTime? lastSyncedAt;

  const AuthState({
    this.isSignedIn = false,
    this.isGuestSession = false,
    this.isInitializing = false,
    this.uid,
    this.email,
    this.displayName,
    this.provider = AuthProviderKind.guest,
    this.firebaseConfigured = false,
    this.isBusy = false,
    this.errorMessage,
    this.infoMessage,
    this.lastSyncedAt,
  });

  bool get canEnterApp => isSignedIn || isGuestSession;

  AuthState copyWith({
    bool? isSignedIn,
    bool? isGuestSession,
    bool? isInitializing,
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
    String? infoMessage,
    bool clearInfo = false,
    DateTime? lastSyncedAt,
  }) {
    return AuthState(
      isSignedIn: isSignedIn ?? this.isSignedIn,
      isGuestSession: isGuestSession ?? this.isGuestSession,
      isInitializing: isInitializing ?? this.isInitializing,
      uid: clearUid ? null : (uid ?? this.uid),
      email: clearEmail ? null : (email ?? this.email),
      displayName: clearDisplayName ? null : (displayName ?? this.displayName),
      provider: provider ?? this.provider,
      firebaseConfigured: firebaseConfigured ?? this.firebaseConfigured,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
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
            isInitializing: Firebase.apps.isNotEmpty,
          ),
        ) {
    _bindFirebase();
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
      state = state.copyWith(
        isSignedIn: false,
        isInitializing: false,
        clearUid: true,
        clearEmail: true,
        clearDisplayName: true,
        provider: AuthProviderKind.guest,
        firebaseConfigured: Firebase.apps.isNotEmpty,
        isBusy: false,
      );
      return;
    }

    final isGoogle = user.providerData.any((p) => p.providerId == 'google.com');
    final fallbackName = (user.email ?? '').split('@').first;
    state = state.copyWith(
      isSignedIn: true,
      isGuestSession: false,
      isInitializing: false,
      uid: user.uid,
      email: user.email,
      displayName:
          (user.displayName != null && user.displayName!.trim().isNotEmpty)
              ? user.displayName
              : (fallbackName.isNotEmpty ? fallbackName : 'Account'),
      provider: isGoogle ? AuthProviderKind.google : AuthProviderKind.email,
      firebaseConfigured: true,
      isBusy: false,
      clearError: true,
      clearInfo: true,
    );
  }

  String _friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'user-not-found':
      case 'invalid-credential':
      case 'wrong-password':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'operation-not-allowed':
        return 'Enable this sign-in method in Firebase Console (superwave-delve).';
      case 'popup-blocked':
        return 'Sign-in popup was blocked by your browser.';
      case 'popup-closed-by-user':
        return 'Sign-in popup closed before finishing.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return e.message ?? 'Authentication failed (${e.code}).';
    }
  }

  void markSynced() {
    state = state.copyWith(lastSyncedAt: DateTime.now(), clearError: true);
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearInfo: true);
  }

  void setValidationError(String message) {
    state = state.copyWith(errorMessage: message, clearInfo: true);
  }

  /// Lets a user enter the app using local browser storage without signing in.
  void continueLocally() {
    state = state.copyWith(
      isGuestSession: true,
      isSignedIn: false,
      displayName: 'Local Mode',
      provider: AuthProviderKind.guest,
      clearError: true,
      clearInfo: true,
    );
  }

  Future<bool> signInWithEmail(String email, String password) async {
    if (Firebase.apps.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Firebase is not initialized on this device.',
        clearInfo: true,
      );
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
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
        errorMessage: _friendlyAuthError(e),
      );
      return false;
    } catch (e) {
      state = state.copyWith(isBusy: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> createAccountWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (Firebase.apps.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Firebase is not initialized on this device.',
        clearInfo: true,
      );
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final cleanName = displayName?.trim() ?? '';
      if (cleanName.isNotEmpty && cred.user != null) {
        await cred.user!.updateDisplayName(cleanName);
        await cred.user!.reload();
      }
      _applyFirebaseUser(FirebaseAuth.instance.currentUser ?? cred.user);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: _friendlyAuthError(e),
      );
      return false;
    } catch (e) {
      state = state.copyWith(isBusy: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    if (Firebase.apps.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Firebase is not initialized on this device.',
        clearInfo: true,
      );
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      final cleanEmail = email.trim();
      await FirebaseAuth.instance.sendPasswordResetEmail(email: cleanEmail);
      state = state.copyWith(
        isBusy: false,
        infoMessage: 'Password reset link sent to $cleanEmail.',
      );
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: _friendlyAuthError(e),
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
        errorMessage: 'Firebase is not initialized on this device.',
        clearInfo: true,
      );
      return false;
    }
    if (!kIsWeb) {
      state = state.copyWith(
        errorMessage: 'Use email sign-in or Google Sign-In in the web app.',
      );
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      final cred =
          await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
      _applyFirebaseUser(cred.user);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: _friendlyAuthError(e),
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
