import 'dart:io';

import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class SocialAuthService {
  FirebaseAuth? _firebaseAuth;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId: dotenv.env['GOOGLE_WEB_CLIENT_ID'],
  );

  // Initialize Firebase Auth when needed
  FirebaseAuth get firebaseAuth {
    _firebaseAuth ??= FirebaseAuth.instance;
    return _firebaseAuth!;
  }

  // Ensure Firebase is initialized before using it
  Future<void> _ensureFirebaseInitialized() async {
    try {
      // This will throw an exception if Firebase is not initialized
      await firebaseAuth.currentUser;
    } catch (e) {
      debugPrint("⚠️ Firebase not initialized yet, waiting...");
      // Wait a bit and try again
      await Future.delayed(const Duration(milliseconds: 500));
      await firebaseAuth.currentUser;
    }
  }

  // Google Sign-In
  Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      debugPrint("🔵 Starting Google Sign-In");

      // Ensure Firebase is initialized
      await _ensureFirebaseInitialized();

      // Sign out first to ensure clean state
      await _googleSignIn.signOut();

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        debugPrint("❌ Google Sign-In cancelled by user");
        return null;
      }

      debugPrint("✅ Google user selected: ${googleUser.email}");

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        throw Exception('Failed to get Google authentication tokens');
      }

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final UserCredential userCredential =
          await firebaseAuth.signInWithCredential(credential);

      if (userCredential.user == null) {
        throw Exception('Failed to sign in with Google');
      }

      // Get the Firebase ID token
      final String? firebaseToken = await userCredential.user!.getIdToken();

      if (firebaseToken == null) {
        throw Exception('Failed to get Firebase token');
      }

      debugPrint("🎯 Firebase token obtained for Google user");

      return {
        'firebaseToken': firebaseToken,
        'provider': 'google',
        'email': userCredential.user!.email,
        'displayName': userCredential.user!.displayName,
        'photoURL': userCredential.user!.photoURL,
        'uid': userCredential.user!.uid,
      };
    } catch (e) {
      debugPrint("❌ Google Sign-In error: $e");
      rethrow;
    }
  }

  // Apple Sign-In
  Future<Map<String, dynamic>?> signInWithApple() async {
    try {
      debugPrint("🍎 Starting Apple Sign-In");

      // Ensure Firebase is initialized
      await _ensureFirebaseInitialized();

      // Check if Apple Sign-In is available
      if (!Platform.isIOS || !(await SignInWithApple.isAvailable())) {
        throw Exception('Apple Sign-In is not available on this device');
      }

      // Generate nonce for security
      final String nonce = _generateNonce();
      final String hashedNonce = sha256.convert(utf8.encode(nonce)).toString();

      // Request Apple Sign-In
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );

      debugPrint("✅ Apple credentials received");

      // Create Firebase credential
      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: appleCredential.identityToken,
        rawNonce: nonce,
      );

      // Sign in to Firebase
      final UserCredential userCredential =
          await firebaseAuth.signInWithCredential(oauthCredential);

      if (userCredential.user == null) {
        throw Exception('Failed to sign in with Apple');
      }

      // Get the Firebase ID token
      final String? firebaseToken = await userCredential.user!.getIdToken();

      if (firebaseToken == null) {
        throw Exception('Failed to get Firebase token');
      }

      debugPrint("🎯 Firebase token obtained for Apple user");

      // Apple might not provide email on subsequent sign-ins
      String? email = userCredential.user!.email ?? appleCredential.email;
      String? displayName = userCredential.user!.displayName;

      // Construct display name from Apple's full name if not available
      if (displayName == null && appleCredential.givenName != null) {
        displayName =
            '${appleCredential.givenName ?? ''} ${appleCredential.familyName ?? ''}'
                .trim();
      }

      return {
        'firebaseToken': firebaseToken,
        'provider': 'apple',
        'email': email,
        'displayName': displayName,
        'photoURL': userCredential.user!.photoURL,
        'uid': userCredential.user!.uid,
        'givenName': appleCredential.givenName,
        'familyName': appleCredential.familyName,
      };
    } catch (e) {
      debugPrint("❌ Apple Sign-In error: $e");
      rethrow;
    }
  }

  // Generate secure nonce for Apple Sign-In
  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  // Sign out from all providers
  Future<void> signOut() async {
    try {
      await Future.wait([
        firebaseAuth.signOut(),
        _googleSignIn.signOut(),
      ]);
      debugPrint("✅ Signed out from all providers");
    } catch (e) {
      debugPrint("❌ Sign out error: $e");
      rethrow;
    }
  }
}
