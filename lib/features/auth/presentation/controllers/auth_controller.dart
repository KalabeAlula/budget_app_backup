import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Provider;
import 'package:riverpod/riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:logger/logger.dart';
import 'dart:typed_data';

final authControllerProvider =
    ChangeNotifierProvider.autoDispose<AuthController>(
        (ref) => AuthController());

final authStateProvider = StreamProvider<supabase.User?>((ref) {
  return ref.read(authControllerProvider).authStateChange;
});

class AuthController extends ChangeNotifier {
  final supabase.SupabaseClient _supabase = supabase.Supabase.instance.client;
  final Logger logger = Logger();
  bool _isObscure = true;
  bool get isObscure => _isObscure;

  Stream<supabase.User?> get authStateChange => _supabase.auth.onAuthStateChange
      .map((event) => event.session?.user);

  bool isSignedIn = false;

  Future<void> isLoggedIn() async {
    _supabase.auth.onAuthStateChange.listen((event) {
      isSignedIn = event.session?.user != null;
      notifyListeners();
    });
  }

  void toggleObscure() {
    _isObscure = !_isObscure;
    notifyListeners();
  }

  Future<void> createUserWithEmailAndPassword(
      BuildContext context,
      String firstName,
      String lastName,
      String phoneNumber,
      String email,
      String password,
      {Uint8List? profilePicBytes}) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'phone_number': phoneNumber,
        },
      );
      if (response.user == null) throw Exception('Registration failed');

      String? profilePicUrl;
      if (profilePicBytes != null) {
        profilePicUrl =
            await _uploadProfilePic(profilePicBytes, response.user!.id);
      }

      await _supabase.from('users').insert({
        'id': response.user!.id,
        'first_name': firstName,
        'last_name': lastName,
        'phone_number': phoneNumber,
        'email': email,
        'profile_pic': profilePicUrl ?? _getRandomAvatar(),
        'created_at': DateTime.now().toIso8601String(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registration successful!")),
      );
    } catch (e) {
      logger.e("Error Creating User: ${e.toString()}");
      _showErrorDialog(context, e.toString());
    }
  }

  Future<void> signInWithEmailAndPassword(
      BuildContext context, String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) throw Exception('Login failed');
    } catch (e) {
      logger.e("Error Signing In: ${e.toString()}");
      _showErrorDialog(context, e.toString());
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<void> resetPassword(BuildContext context, String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password reset email sent")),
      );
    } catch (e) {
      logger.e("Error Resetting Password: ${e.toString()}");
      _showErrorDialog(context, e.toString());
    }
  }

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final response =
          await _supabase.from('users').select().eq('id', uid).single();
      return response;
    } catch (e) {
      logger.e("Error Fetching User Data: ${e.toString()}");
      return null;
    }
  }

  Future<void> signInWithGoogle(BuildContext context) async {
    try {
      await _supabase.auth.signInWithOAuth(
        supabase.Provider.google,
        redirectTo: 'https://example.com',
      );
      final session = _supabase.auth.currentSession;
      if (session == null) throw Exception('Google sign-in was canceled.');
      final user = session.user;
      if (user == null) throw Exception('User information not available');

      try {
        final userDoc =
            await _supabase.from('users').select().eq('id', user.id).single();
        // If we get here, the user exists
      } catch (e) {
        // User doesn't exist, create a new record
        await _supabase.from('users').insert({
          'id': user.id,
          'first_name': user.userMetadata?['first_name'] ?? "User",
          'last_name': user.userMetadata?['last_name'] ?? "",
          'email': user.email,
          'profile_pic': user.userMetadata?['avatar_url'],
          'created_at': DateTime.now().toIso8601String(),
          'phone_number': '', // Initialize with empty string
        });
      }

      logger.i("Signed in with Google successfully.");
      notifyListeners();
    } catch (e) {
      logger.e("Error Signing In with Google: ${e.toString()}");
      _showErrorDialog(
          context, "Failed to sign in with Google. Please try again.");
    }
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  String _getRandomAvatar() {
    // Implement logic to return a random avatar URL
    return "https://example.com/avatar.png";
  }

  Future<String?> _uploadProfilePic(Uint8List imageBytes, String userId) async {
    try {
      final fileName = 'profile_$userId.png';
      final storageResponse = await _supabase.storage
          .from('profile-pictures')
          .uploadBinary(fileName, imageBytes,
              fileOptions: const supabase.FileOptions(upsert: true));

      if (storageResponse.isEmpty) {
        logger.e('Error uploading profile picture: Empty response');
        return null;
      }

      final publicUrl =
          _supabase.storage.from('profile-pictures').getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      logger.e('Exception during profile picture upload: ${e.toString()}');
      return null;
    }
  }
}
