// Authentication logic migrated from view_model.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'dart:typed_data';

class AuthController {
  final SupabaseClient _supabase = Supabase.instance.client;
  final Logger logger = Logger();

  Future<String?> uploadProfilePic(Uint8List imageBytes, String userId) async {
    try {
      final fileName = 'profile_$userId.png';
      await _supabase.storage
          .from('profile-pictures')
          .uploadBinary(fileName, imageBytes, fileOptions: FileOptions(upsert: true));
      
      final publicUrl = _supabase.storage.from('profile-pictures').getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      logger.e('Exception during profile picture upload: \${e.toString()}');
      return null;
    }
  }

  Future<void> createUserWithEmailAndPassword(
    BuildContext context,
    String firstName,
    String lastName,
    String phoneNumber,
    String email,
    String password,
    {Uint8List? profilePicBytes}
  ) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'phoneNumber': phoneNumber,
        },
      );
      if (response.user == null) throw Exception('Registration failed');
      String? profilePicUrl;
      if (profilePicBytes != null) {
        profilePicUrl = await uploadProfilePic(profilePicBytes, response.user!.id);
      }
      await _supabase.from('users').insert({
        'id': response.user!.id,
        'firstName': firstName,
        'lastName': lastName,
        'phoneNumber': phoneNumber,
        'email': email,
        'profilePic': profilePicUrl ?? getRandomAvatar(),
        'createdAt': DateTime.now().toIso8601String(),
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registration successful!")),
      );
    } catch (e) {
      logger.e("Error Creating User: \${e.toString()}");
      _showErrorDialog(context, e.toString());
    }
  }

  // ... (other authentication logic)

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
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

  String getRandomAvatar() {
    // Implement logic to return a random avatar URL
    return "https://example.com/avatar.png";
  }
}
