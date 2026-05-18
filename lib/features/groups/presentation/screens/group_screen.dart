import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budget_app/features/groups/presentation/controllers/group_controller.dart';
import 'package:budget_app/config/routes/app_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GroupScreen extends ConsumerStatefulWidget {
  final String? groupId;

  const GroupScreen({Key? key, this.groupId}) : super(key: key);

  @override
  ConsumerState<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends ConsumerState<GroupScreen> {
  String? _groupId;
  Map<String, dynamic>? _groupData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGroupData();
  }

  Future<void> _loadGroupData() async {
    setState(() {
      _isLoading = true;
    });

    if (widget.groupId != null) {
      _groupId = widget.groupId;
      final groupController = ref.read(groupControllerProvider);
      _groupData = await groupController.fetchGroupData(_groupId!);
    } else {
      // If no groupId provided, try to get the user's first group
      final groupController = ref.read(groupControllerProvider);
      final userGroups = await groupController.getUserGroups();
      if (userGroups.isNotEmpty) {
        _groupId = userGroups.first['id'];
        _groupData = userGroups.first;
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_groupData != null ? _groupData!['relationship_name'] ?? 'Our Relationship' : 'Love8'),
        actions: [
          if (_groupId != null)
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.pushNamed(
                  context, 
                  AppRouter.relationshipSettings,
                  arguments: {'groupId': _groupId},
                );
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _groupId == null
              ? _buildCreateGroupPrompt()
              : _buildGroupContent(),
    );
  }

  Widget _buildCreateGroupPrompt() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'You don\'t have a relationship yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _createNewGroup,
            child: const Text('Create Relationship'),
          ),
        ],
      ),
    );
  }

  Future<void> _createNewGroup() async {
    final user = Supabase.instance.client.auth.currentUser;
    
    if (user != null) {
      final userData = await Supabase.instance.client.from('users')
          .select()
          .eq('id', user.id)
          .single();
      
      final userName = '${userData['first_name']} ${userData['last_name']}';
      final profilePic = userData['profile_pic'];
      
      final groupController = ref.read(groupControllerProvider);
      final groupData = await groupController.createGroup(
        user.id,
        userName,
        profilePic,
      );
      
      if (groupData != null) {
        setState(() {
          _groupId = groupData['id'];
          _groupData = groupData;
        });
        
        // Create a default pet for the new group
        await groupController.createPet(_groupId!, 'Buddy', 'dog');
      }
    }
  }

  Widget _buildGroupContent() {
    // Get user details from the couple data
    final user1Details = _groupData?['user1_details'] ?? {};
    final user2Details = _groupData?['user2_details'];
    
    List<Map<String, dynamic>> members = [];
    
    if (user1Details.isNotEmpty) {
      members.add({
        'uid': _groupData?['user1id'],
        'firstName': user1Details['firstName'],
        'lastName': user1Details['lastName'],
        'profilePic': user1Details['profilePic'],
      });
    }
    
    if (user2Details != null) {
      members.add({
        'uid': _groupData?['user2id'],
        'firstName': user2Details['firstName'],
        'lastName': user2Details['lastName'],
        'profilePic': user2Details['profilePic'],
      });
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPartnerSection(members),
            const SizedBox(height: 24),
            _buildFeatureGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnerSection(List<Map<String, dynamic>> members) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Relationship',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final member in members)
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: NetworkImage(member['profilePic']),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${member['firstName']} ${member['lastName']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                if (members.length < 2)
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.grey[300],
                        child: const Icon(Icons.person_add, size: 40, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _invitePartner,
                        child: const Text('Invite Partner'),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _invitePartner() async {
    if (_groupId != null) {
      final groupController = ref.read(groupControllerProvider);
      await groupController.shareGroupInvite(_groupId!, _groupData?['relationship_name'] ?? 'Our Relationship');
    }
  }

  Widget _buildFeatureGrid() {
    final features = [
      {
        'title': 'Location',
        'icon': Icons.location_on,
        'color': Colors.red,
        'route': AppRouter.location,
      },
      {
        'title': 'Diary',
        'icon': Icons.book,
        'color': Colors.blue,
        'route': AppRouter.diary,
      },
      {
        'title': 'Pet',
        'icon': Icons.pets,
        'color': Colors.brown,
        'route': AppRouter.pet,
      },
      {
        'title': 'Time Capsule',
        'icon': Icons.access_time,
        'color': Colors.purple,
        'route': AppRouter.timeCapsule,
      },
      {
        'title': 'Milestones',
        'icon': Icons.celebration,
        'color': Colors.orange,
        'route': AppRouter.milestone,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final feature = features[index];
        return _buildFeatureCard(
          title: feature['title'] as String,
          icon: feature['icon'] as IconData,
          color: feature['color'] as Color,
          route: feature['route'] as String,
        );
      },
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          if (_groupId != null) {
            Navigator.pushNamed(
              context,
              route,
              arguments: {'groupId': _groupId},
            );
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
