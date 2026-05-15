import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'local_database_service.dart';
import 'app_flow_service.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);
  final LocalDatabaseService _localDb = LocalDatabaseService();
  static const String _isLoggedInKey = 'is_logged_in';

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  // Save user data to SharedPreferences
  Future<void> saveUserData({
    required String userId,
    required String email,
    String? name,
    String? photoUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, true);

    await _localDb.saveUserProfile({
      'userId': userId,
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
    });

    await _upsertUserProfile(
      userId: userId,
      email: email,
      name: name,
      photoUrl: photoUrl,
    );
  }

  Future<void> _upsertUserProfile({
    required String userId,
    String? email,
    String? name,
    String? photoUrl,
    String? bio,
    String? socialHandle,
    bool? isPremiumMember,
  }) async {
    final Map<String, dynamic> data = {};

    if (name != null && name.isNotEmpty) {
      data['name'] = name;
    }
    if (email != null && email.isNotEmpty) {
      data['email'] = email;
    }
    if (photoUrl != null && photoUrl.isNotEmpty) {
      data['photoUrl'] = photoUrl;
      data['profileImage'] = photoUrl;
    }
    if (isPremiumMember != null) {
      data['isPremiumMember'] = isPremiumMember;
    }

    if (data.isEmpty) {
      return;
    }

    data['updatedAt'] = ServerValue.timestamp;

    try {
      await _database.ref('users/$userId/profile').update(data);
    } catch (_) {}
  }

  // Get user data with instant cache return and background sync
  Future<Map<String, dynamic>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    bool isPremium = prefs.getBool('isPremiumMember') ?? false;
    String? userId = currentUser?.uid;

    if (userId == null) {
      return {
        'userId': null,
        'email': null,
        'name': null,
        'isPremiumMember': isPremium,
        'photoUrl': null,
      };
    }

    // 1. Try to get cached profile from SQLite first
    final cachedProfile = await _localDb.getUserProfile(userId);
    Map<String, dynamic>? formattedCache;

    if (cachedProfile != null) {
      formattedCache = {
        'userId': userId,
        'email': cachedProfile['email'],
        'name': cachedProfile['name'],
        'isPremiumMember': cachedProfile['isPremiumMember'] == true,
        'photoUrl': cachedProfile['photoUrl'],
        'photoURL': cachedProfile['photoUrl'],
        'profileImage': cachedProfile['photoUrl'],
      };
      
      // If we have cache, trigger background sync and return cache immediately
      _syncProfileInBackground(userId, prefs);
      return formattedCache;
    }

    // 2. No cache, must wait for Firebase
    return await _fetchProfileFromFirebase(userId, prefs);
  }

  // Background sync helper
  void _syncProfileInBackground(String userId, SharedPreferences prefs) {
    _fetchProfileFromFirebase(userId, prefs).catchError((_) => {});
  }

  // Actual Firebase fetch logic
  Future<Map<String, dynamic>> _fetchProfileFromFirebase(
    String userId,
    SharedPreferences prefs,
  ) async {
    String? name;
    String? email;
    String? photoUrl;
    bool isPremium = prefs.getBool('isPremiumMember') ?? false;

    try {
      // Ensure the profile node is kept in sync for future instant reads
      await _database.ref('users/$userId/profile').keepSynced(true);
      
      final DataSnapshot snap =
          await _database.ref('users/$userId/profile').get();
          
      if (snap.exists && snap.value is Map) {
        final data =
            Map<String, dynamic>.from(snap.value as Map<dynamic, dynamic>);
        name = data['name']?.toString();
        email = data['email']?.toString();
        photoUrl = data['photoUrl'] ?? data['profileImage'] ?? data['photoURL'];
        final dbPremium = data['isPremiumMember'];

        final Map<String, dynamic> updateMap = {'userId': userId};

        if (name != null && name.isNotEmpty) updateMap['name'] = name;
        if (email != null && email.isNotEmpty) updateMap['email'] = email;
        if (photoUrl != null && photoUrl.isNotEmpty) {
          updateMap['photoUrl'] = photoUrl;
        }
        if (dbPremium is bool) {
          isPremium = dbPremium;
          updateMap['isPremiumMember'] = dbPremium;
          await prefs.setBool('isPremiumMember', isPremium);
        }

        await _localDb.saveUserProfile(updateMap);
      }
    } catch (e) {
      // Return whatever we have (even if empty) on error
    }

    return {
      'userId': userId,
      'email': email,
      'name': name,
      'isPremiumMember': isPremium,
      'photoUrl': photoUrl,
      'photoURL': photoUrl,
      'profileImage': photoUrl,
    };
  }

  // Update premium membership status
  Future<void> updatePremiumStatus(bool isPremium) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isPremiumMember', isPremium);
    final String? userId = currentUser?.uid;
    if (userId != null) {
      await _localDb.saveUserProfile({
        'userId': userId,
        'isPremiumMember': isPremium,
      });
      await _upsertUserProfile(
        userId: userId,
        isPremiumMember: isPremium,
      );
    }
  }

  // Clear user data from SharedPreferences
  Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
    final userId = currentUser?.uid;
    if (userId != null) {
      await _localDb.clearUserProfile(userId);
    }
  }

  // Sign up with email and password
  Future<UserCredential?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name if provided
      if (name != null && credential.user != null) {
        await credential.user!.updateDisplayName(name);
      }

      // Save user data to SharedPreferences
      await saveUserData(
        userId: credential.user!.uid,
        email: email,
        name: name,
        photoUrl: credential.user?.photoURL,
      );

      // Sync premium from server into local after sign up/login
      try {
        final DataSnapshot snap = await _database
            .ref('users/${credential.user!.uid}/profile/isPremiumMember')
            .get();
        if (snap.exists) {
          final isPremium = (snap.value as bool? ?? false);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isPremiumMember', isPremium);
        }
      } catch (e) {}

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save user data to SharedPreferences
      await saveUserData(
        userId: credential.user!.uid,
        email: email,
        name: credential.user!.displayName,
        photoUrl: credential.user?.photoURL,
      );

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign in anonymously
  Future<UserCredential?> signInAnonymously() async {
    try {
      final credential = await _auth.signInAnonymously();

      // Save user data to SharedPreferences for anonymous user
      await saveUserData(
        userId: credential.user!.uid,
        email: 'guest@anonymous.com', // Placeholder email for anonymous users
        name: 'Guest User',
        photoUrl: credential.user?.photoURL,
      );

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _googleSignIn.signOut();
      await clearUserData();

      // Clear app flow data (intro status, etc.)
      final appFlowService = AppFlowService();
      await appFlowService.clearAppData();
    } catch (e) {
      throw Exception('Failed to sign out: $e');
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    String? displayName,
    String? photoURL,
  }) async {
    try {
      if (currentUser != null) {
        if (displayName != null && displayName.isNotEmpty) {
          await currentUser!.updateDisplayName(displayName);
        }
        if (photoURL != null && photoURL.isNotEmpty) {
          await currentUser!.updatePhotoURL(photoURL);
        }

        if (displayName != null && displayName.isNotEmpty || photoURL != null && photoURL.isNotEmpty) {
          await _localDb.saveUserProfile({
            'userId': currentUser!.uid,
            if (displayName != null) 'name': displayName,
            if (photoURL != null) 'photoUrl': photoURL,
          });
        }

        await _upsertUserProfile(
          userId: currentUser!.uid,
          name: displayName,
          photoUrl: photoURL,
        );
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Delete user account
  Future<void> deleteUserAccount() async {
    try {
      if (currentUser != null) {
        await currentUser!.delete();
        await clearUserData();
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Delete account (alias for deleteUserAccount)
  Future<void> deleteAccount() async {
    await deleteUserAccount();
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'operation-not-allowed':
        return 'This operation is not allowed.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return 'Authentication failed: ${e.message}';
    }
  }

  // Check if email is verified
  bool get isEmailVerified => currentUser?.emailVerified ?? false;

  // Send email verification
  Future<void> sendEmailVerification() async {
    try {
      if (currentUser != null && !currentUser!.emailVerified) {
        await currentUser!.sendEmailVerification();
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Re-authenticate user (required for sensitive operations)
  Future<void> reAuthenticateUser(String password) async {
    try {
      if (currentUser != null && currentUser!.email != null) {
        final credential = EmailAuthProvider.credential(
          email: currentUser!.email!,
          password: password,
        );
        await currentUser!.reauthenticateWithCredential(credential);
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign in with Apple
  Future<UserCredential?> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final userCredential = await _auth.signInWithCredential(oauthCredential);

      // Save user data
      await saveUserData(
        userId: userCredential.user!.uid,
        email: userCredential.user?.email ?? 'apple@user.com',
        name:
            userCredential.user?.displayName ??
            [
              appleCredential.givenName,
              appleCredential.familyName,
            ].whereType<String>().join(' ').trim(),
        photoUrl: userCredential.user?.photoURL,
      );

      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('Apple Sign-In failed: $e');
      throw _handleAuthException(e);
    } catch (e) {
      print('Apple Sign-In failed: $e');
      throw Exception('Apple Sign-In failed: $e');
    }
  }

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // 1. Clear previous session to ensure account picker opens
      await _googleSignIn.signOut();

      // 2. Open Google native account picker
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // User cancelled

      // 3. Get Auth Tokens from Google
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // 4. Create Firebase Credential
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 5. Finalize Login with Firebase
      final userCredential = await _auth.signInWithCredential(credential);

      // Save user data
      await saveUserData(
        userId: userCredential.user!.uid,
        email: userCredential.user?.email ?? '',
        name: userCredential.user?.displayName,
        photoUrl: userCredential.user?.photoURL,
      );

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      print('Google Sign-In Error: $e');
      rethrow;
    }
  }
}
