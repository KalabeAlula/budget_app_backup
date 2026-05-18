import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';

class HomeController {
  final SupabaseClient _supabase = Supabase.instance.client;
  final Logger logger = Logger();

  Future<Map<String, dynamic>?> fetchGroupData(String groupId) async {
    try {
      final response =
          await _supabase.from('groups').select().eq('id', groupId).single();
      return response;
    } catch (e) {
      logger.e("Error Fetching Group Data: \\${e.toString()}");
      return null;
    }
  }

  Future<List<String>> getUserGroups() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];
      final response = await _supabase
          .from('groups')
          .select('id')
          .contains('members', [userId]);
      return (response as List)
          .map((group) => group['id'] as String)
          .toList();
    } catch (e) {
      logger.e("Error Fetching User Groups: \${e.toString()}");
      return [];
    }
  }

  // Add more group/home logic as needed.
}
