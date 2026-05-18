import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budget_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:budget_app/features/groups/presentation/controllers/group_controller.dart';
import 'package:budget_app/config/routes/app_router.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authController = ref.watch(authControllerProvider);
    final groupController = ref.watch(groupControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Love8'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authController.signOut();
              if (!mounted) return;
              Navigator.pushReplacementNamed(context, AppRouter.login);
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: groupController.getUserGroups(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final groups = snapshot.data ?? [];

          if (groups.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Start your relationship journey',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create a relationship to connect with your partner',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final user = await authController.getUserData(
                          authController.authStateChange.first
                              .then((value) => value?.id ?? '') as String);
                      if (user != null) {
                        await groupController.createGroup(
                          user['id'],
                          '${user['firstName']} ${user['lastName']}',
                          user['profilePic'],
                        );
                        setState(() {}); // Refresh the UI
                      }
                    },
                    icon: const Icon(Icons.favorite),
                    label: const Text('Create Relationship'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final group = groups[index];
              final members =
                  List<Map<String, dynamic>>.from(group['members'] ?? []);
              final relationshipName =
                  group['relationshipName'] ?? 'Our Relationship';

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: InkWell(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRouter.group,
                      arguments: {'groupId': group['id']},
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                relationshipName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.pink.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.favorite,
                                      size: 16, color: Colors.pink),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Active',
                                    style: TextStyle(
                                      color: Colors.pink[700],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            for (final member in members)
                              Padding(
                                padding: const EdgeInsets.only(right: 16),
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 30,
                                      backgroundImage:
                                          NetworkImage(member['profilePic']),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${member['firstName']} ${member['lastName']}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            if (members.length < 2)
                              Column(
                                children: [
                                  CircleAvatar(
                                    radius: 30,
                                    backgroundColor: Colors.grey[300],
                                    child: const Icon(Icons.person_add,
                                        size: 30, color: Colors.grey),
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () {
                                      groupController.shareGroupInvite(
                                        group['id'],
                                        relationshipName,
                                      );
                                    },
                                    child: const Text('Invite Partner'),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildFeatureButton(
                              'Diary',
                              Icons.book,
                              Colors.blue,
                              () {
                                Navigator.pushNamed(
                                  context,
                                  AppRouter.diary,
                                  arguments: {'groupId': group['id']},
                                );
                              },
                            ),
                            _buildFeatureButton(
                              'Location',
                              Icons.location_on,
                              Colors.red,
                              () {
                                Navigator.pushNamed(
                                  context,
                                  AppRouter.location,
                                  arguments: {'groupId': group['id']},
                                );
                              },
                            ),
                            _buildFeatureButton(
                              'Pet',
                              Icons.pets,
                              Colors.brown,
                              () {
                                Navigator.pushNamed(
                                  context,
                                  AppRouter.pet,
                                  arguments: {'groupId': group['id']},
                                );
                              },
                            ),
                            _buildFeatureButton(
                              'More',
                              Icons.more_horiz,
                              Colors.purple,
                              () {
                                Navigator.pushNamed(
                                  context,
                                  AppRouter.group,
                                  arguments: {'groupId': group['id']},
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });

          switch (index) {
            case 0:
              // Already on home
              break;
            case 1:
              // Navigate to first group's location screen if available
              _navigateToFirstGroupFeature(AppRouter.location);
              break;
            case 2:
              Navigator.pushNamed(context, AppRouter.profile);
              break;
            case 3:
              Navigator.pushNamed(context, AppRouter.settings);
              break;
          }
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on),
            label: 'Location',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final user = await authController.getUserData(authController
              .authStateChange.first
              .then((value) => value?.id ?? '') as String);
          if (user != null) {
            await groupController.createGroup(
              user['id'],
              '${user['firstName']} ${user['lastName']}',
              user['profilePic'],
            );
            setState(() {}); // Refresh the UI
          }
        },
        child: const Icon(Icons.favorite),
        backgroundColor: Colors.pink,
      ),
    );
  }

  Widget _buildFeatureButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToFirstGroupFeature(String route) async {
    final groupController = ref.read(groupControllerProvider);
    final groups = await groupController.getUserGroups();

    if (groups.isNotEmpty) {
      if (!mounted) return;
      Navigator.pushNamed(
        context,
        route,
        arguments: {'groupId': groups.first['id']},
      );
    }
  }
}
