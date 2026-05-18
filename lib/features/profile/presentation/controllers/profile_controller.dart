import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';

final profileControllerProvider =
    ChangeNotifierProvider.autoDispose<ProfileController>(
        (ref) => ProfileController());

class ProfileController extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  final Logger logger = Logger();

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
        final uploadedUrl = await _uploadProfilePic(profilePicBytes, user.id);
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
      notifyListeners();
    } on PostgrestException catch (e) {
      logger.e('Error updating profile: ${e.toString()}');
      _showErrorDialog(context, 'Error: ${e.message}');
    } catch (e) {
      logger.e('Error updating profile: ${e.toString()}');
      _showErrorDialog(context, 'Failed to update profile.');
    }
  }

  Future<String?> _uploadProfilePic(Uint8List imageBytes, String userId) async {
    try {
      final fileName = 'profile_$userId.png';
      final storageResponse = await _supabase.storage
          .from('profile-pictures')
          .uploadBinary(fileName, imageBytes,
              fileOptions: const FileOptions(upsert: true));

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
}
