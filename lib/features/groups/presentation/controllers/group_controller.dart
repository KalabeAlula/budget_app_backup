import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';
import 'package:share_plus/share_plus.dart';

final groupControllerProvider = ChangeNotifierProvider.autoDispose<GroupController>((ref) => GroupController());

class GroupController extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  final Logger logger = Logger();

  User? getCurrentUser() => _supabase.auth.currentUser;

  Future<Map<String, dynamic>?> fetchUserData(String userId) async {
    try {
      final response = await _supabase.from('users').select().eq('id', userId).single();
      return response;
    } catch (e) {
      logger.e("Error fetching user data: ${e.toString()}");
      return null;
    }
  }

  Future<Map<String, dynamic>?> createGroup(
      String userId,
      String userName,
      String profilePicUrl) async {
    try {
      final coupleId = const Uuid().v4();
      final coupleData = {
        'id': coupleId,
        'user1id': userId,
        'created_at': DateTime.now().toIso8601String(),
        'status': 'pending',
        'relationship_name': 'Our Relationship',
        'user1_details': {
          'firstName': userName.split(' ').first,
          'lastName': userName.split(' ').length > 1 ? userName.split(' ').last : '',
          'profilePic': profilePicUrl,
        }
      };

      await _supabase.from('couples').insert(coupleData);

      return coupleData;
    } catch (e) {
      logger.e("Error Creating Couple: ${e.toString()}");
      return null;
    }
  }

  Future<void> addMemberToGroup(
      String coupleId,
      String userId,
      String userName,
      String profilePicUrl) async {
    try {
      await _supabase.from('couples').update({
        'user2id': userId,
        'status': 'active',
        'user2_details': {
          'firstName': userName.split(' ').first,
          'lastName': userName.split(' ').length > 1 ? userName.split(' ').last : '',
          'profilePic': profilePicUrl,
        }
      }).eq('id', coupleId);
    } catch (e) {
      logger.e("Error Adding Partner to Couple: ${e.toString()}");
    }
  }

  Future<void> updateMemberLocation(
      String userId,
      double latitude,
      double longitude, {
        required int battery,
        required double speed,
        String? name,
        String? profilePic,
        String? wifiNetwork,
      }) async {
    try {
      final locationData = {
        'userid': userId,
        'latitude': latitude,
        'longitude': longitude,
        'battery': battery,
        'speed': speed,
        'timestamp': DateTime.now().toIso8601String(),
        'wifi_network': wifiNetwork ?? 'Unknown',
      };

      if (name != null) locationData['name'] = name;
      if (profilePic != null) locationData['profile_pic'] = profilePic;

      // First try to update existing location
      final result = await _supabase.from('locations')
          .update(locationData)
          .eq('userid', userId);

      // If no rows were affected, insert new location
      if (result == null || result.isEmpty) {
        await _supabase.from('locations').insert(locationData);
      }

      // Update user's last location in users table
      await _supabase.from('users').update({
        'last_active': DateTime.now().toIso8601String(),
        'battery_level': battery,
        'wifi_network': wifiNetwork,
        'last_location': {'latitude': latitude, 'longitude': longitude},
      }).eq('id', userId);
    } catch (e) {
      logger.e("Error Updating Location: ${e.toString()}");
    }
  }

  Future<Map<String, dynamic>?> fetchGroupData(String coupleId) async {
    try {
      final response = await _supabase.from('couples').select().eq('id', coupleId).single();
      return response;
    } catch (e) {
      logger.e("Error Fetching Couple Data: ${e.toString()}");
      return null;
    }
  }

  Stream<Map<String, dynamic>> getGroupStream(String coupleId) {
    return _supabase.from('couples')
        .stream(primaryKey: ['id'])
        .eq('id', coupleId)
        .map((event) => event.isNotEmpty ? event.first : {});
  }

  Future<List<Map<String, dynamic>>> getUserGroups() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final couples = await _supabase.from('couples')
          .select()
          .or('user1id.eq.${user.id},user2id.eq.${user.id}');

      return List<Map<String, dynamic>>.from(couples);
    } catch (e) {
      logger.e("Error Fetching User Couples: ${e.toString()}");
      return [];
    }
  }

  Future<void> sendEmergencyAlert(String coupleId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final userData = await _supabase.from('users')
          .select()
          .eq('id', user.id)
          .single();

      final alertData = {
        'userid': user.id,
        'user_name': '${userData['first_name']} ${userData['last_name']}',
        'timestamp': DateTime.now().toIso8601String(),
      };

      final coupleData = await _supabase.from('couples')
          .select()
          .eq('id', coupleId)
          .single();

      List<dynamic> alerts = List.from(coupleData['emergency_alerts'] ?? []);
      alerts.add(alertData);

      await _supabase.from('couples').update({
        'emergency_alerts': alerts,
      }).eq('id', coupleId);

      // Trigger notifications to partner
      // This would typically be handled by a server-side function
    } catch (e) {
      logger.e("Error Sending Emergency Alert: ${e.toString()}");
    }
  }

  Future<void> shareGroupInvite(String coupleId, String relationshipName) async {
    final inviteLink = 'https://yourapp.com/join?coupleId=$coupleId';
    await Share.share(
      'Join me on Love8 App: $inviteLink',
      subject: 'Love8 App Invitation',
    );
  }

  // Love8 specific features

  // Create diary entry
  Future<void> createDiaryEntry(
      String coupleId,
      String content,
      String mood,
      List<String> images,
      bool isPrivate) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      await _supabase.from('diaries').insert({
        'coupleid': coupleId,
        'authorid': user.id,
        'content': content,
        'mood': mood,
        'images': images,
        'created_at': DateTime.now().toIso8601String(),
        'is_private': isPrivate,
      });

      notifyListeners();
    } catch (e) {
      logger.e("Error Creating Diary Entry: ${e.toString()}");
    }
  }

  // Get diary entries
  Future<List<Map<String, dynamic>>> getDiaryEntries(String coupleId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final entries = await _supabase.from('diaries')
          .select()
          .eq('coupleid', coupleId)
          .or('is_private.eq.false,authorid.eq.${user.id}')
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(entries);
    } catch (e) {
      logger.e("Error Fetching Diary Entries: ${e.toString()}");
      return [];
    }
  }

  // Create time capsule
  Future<void> createTimeCapsule(
      String coupleId,
      String content,
      List<String> images,
      DateTime openDate) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      await _supabase.from('time_capsules').insert({
        'coupleid': coupleId,
        'createdbyid': user.id,
        'content': content,
        'images': images,
        'open_date': openDate.toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
        'is_opened': false,
      });

      notifyListeners();
    } catch (e) {
      logger.e("Error Creating Time Capsule: ${e.toString()}");
    }
  }

  // Get time capsules
  Future<List<Map<String, dynamic>>> getTimeCapsules(String coupleId) async {
    try {
      final capsules = await _supabase.from('time_capsules')
          .select()
          .eq('coupleid', coupleId)
          .order('open_date', ascending: true);

      return List<Map<String, dynamic>>.from(capsules);
    } catch (e) {
      logger.e("Error Fetching Time Capsules: ${e.toString()}");
      return [];
    }
  }

  // Open time capsule
  Future<void> openTimeCapsule(String capsuleId) async {
    try {
      await _supabase.from('time_capsules')
          .update({'is_opened': true})
          .eq('id', capsuleId);

      notifyListeners();
    } catch (e) {
      logger.e("Error Opening Time Capsule: ${e.toString()}");
    }
  }

  // Create milestone
  Future<void> createMilestone(
      String coupleId,
      String title,
      String description,
      DateTime date,
      List<String> images) async {
    try {
      await _supabase.from('milestones').insert({
        'coupleid': coupleId,
        'title': title,
        'description': description,
        'date': date.toIso8601String(),
        'images': images,
        'created_at': DateTime.now().toIso8601String(),
      });

      notifyListeners();
    } catch (e) {
      logger.e("Error Creating Milestone: ${e.toString()}");
    }
  }

  // Get milestones
  Future<List<Map<String, dynamic>>> getMilestones(String coupleId) async {
    try {
      final milestones = await _supabase.from('milestones')
          .select()
          .eq('coupleid', coupleId)
          .order('date', ascending: false);

      return List<Map<String, dynamic>>.from(milestones);
    } catch (e) {
      logger.e("Error Fetching Milestones: ${e.toString()}");
      return [];
    }
  }

  // Pet features
  Future<Map<String, dynamic>?> createPet(
      String coupleId,
      String name,
      String type) async {
    try {
      final petData = {
        'coupleid': coupleId,
        'name': name,
        'type': type,
        'level': 1,
        'happiness': 100,
        'health': 100,
        'last_fed': DateTime.now().toIso8601String(),
        'last_groomed': DateTime.now().toIso8601String(),
        'customizations': {},
      };

      await _supabase.from('pets').insert(petData);

      notifyListeners();
      return petData;
    } catch (e) {
      logger.e("Error Creating Pet: ${e.toString()}");
      return null;
    }
  }

  Future<Map<String, dynamic>?> getPet(String coupleId) async {
    try {
      final pet = await _supabase.from('pets')
          .select()
          .eq('coupleid', coupleId)
          .maybeSingle();

      return pet;
    } catch (e) {
      logger.e("Error Fetching Pet: ${e.toString()}");
      return null;
    }
  }

  Future<void> feedPet(String petId) async {
    try {
      final pet = await _supabase.from('pets')
          .select()
          .eq('id', petId)
          .single();

      int happiness = (pet['happiness'] ?? 0) + 10;
      if (happiness > 100) happiness = 100;

      int health = (pet['health'] ?? 0) + 5;
      if (health > 100) health = 100;

      await _supabase.from('pets').update({
        'last_fed': DateTime.now().toIso8601String(),
        'happiness': happiness,
        'health': health,
      }).eq('id', petId);

      notifyListeners();
    } catch (e) {
      logger.e("Error Feeding Pet: ${e.toString()}");
    }
  }

  Future<void> groomPet(String petId) async {
    try {
      final pet = await _supabase.from('pets')
          .select()
          .eq('id', petId)
          .single();

      int happiness = (pet['happiness'] ?? 0) + 15;
      if (happiness > 100) happiness = 100;

      await _supabase.from('pets').update({
        'last_groomed': DateTime.now().toIso8601String(),
        'happiness': happiness,
      }).eq('id', petId);

      notifyListeners();
    } catch (e) {
      logger.e("Error Grooming Pet: ${e.toString()}");
    }
  }

  Future<void> playWithPet(String petId) async {
    try {
      final pet = await _supabase.from('pets')
          .select()
          .eq('id', petId)
          .single();

      int happiness = (pet['happiness'] ?? 0) + 20;
      if (happiness > 100) happiness = 100;

      int health = (pet['health'] ?? 0) + 10;
      if (health > 100) health = 100;

      await _supabase.from('pets').update({
        'happiness': happiness,
        'health': health,
      }).eq('id', petId);

      notifyListeners();
    } catch (e) {
      logger.e("Error Playing with Pet: ${e.toString()}");
    }
  }

  // Update relationship settings
  Future<void> updateRelationshipSettings(
      String coupleId,
      String relationshipName,
      String? anniversaryDate,
      String? firstMeetDate) async {
    try {
      final updateData = {
        'relationship_name': relationshipName,
      };

      if (anniversaryDate != null) {
        updateData['anniversary_date'] = anniversaryDate;
      }

      if (firstMeetDate != null) {
        updateData['first_meet_date'] = firstMeetDate;
      }

      await _supabase.from('couples').update(updateData).eq('id', coupleId);

      notifyListeners();
    } catch (e) {
      logger.e("Error Updating Relationship Settings: ${e.toString()}");
    }
  }
}
