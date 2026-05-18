import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:supabase/supabase.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'dart:typed_data';

class ProfileController {
  final SupabaseClient _supabase = Supabase.instance.client;
  final Logger logger = Logger();

  Future<String?> uploadProfilePic(Uint8List imageBytes, String userId) async {
    try {
      final fileName = 'profile_$userId.png';
      // Just upload the file without storing the return value
      await _supabase.storage
          .from('profile-pictures')
          .uploadBinary(fileName, imageBytes,
              fileOptions: FileOptions(upsert: true));
      
      final publicUrl =
          _supabase.storage.from('profile-pictures').getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      logger.e('Exception during profile picture upload: ${e.toString()}');
      return null;
    }
  }

  Future<void> updateUserProfile({
    required BuildContext context,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    String? profilePicUrl,
    Uint8List? profilePicBytes,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      String? finalProfilePicUrl = profilePicUrl;
      if (profilePicBytes != null) {
        final uploadedUrl = await uploadProfilePic(profilePicBytes, user.id);
        if (uploadedUrl != null) {
          finalProfilePicUrl = uploadedUrl;
        }
      }

      Map<String, dynamic> updateData = {
        'firstName': firstName,
        'lastName': lastName,
        'phoneNumber': phoneNumber,
      };
      if (finalProfilePicUrl != null) {
        updateData['profilePic'] = finalProfilePicUrl;
      }

      await _supabase.from('users').update(updateData).eq('id', user.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!')),
      );
    } on PostgrestException catch (e) {
      logger.e('Error updating profile: ${e.toString()}');
      _showErrorDialog(context, 'Error: ${e.message}');
    } catch (e) {
      logger.e('Error updating profile: ${e.toString()}');
      _showErrorDialog(context, 'Failed to update profile.');
    }
  }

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
}
