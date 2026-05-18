import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budget_app/features/groups/presentation/controllers/group_controller.dart';
import 'dart:async';
import 'package:intl/intl.dart';

class LocationScreen extends ConsumerStatefulWidget {
  final String groupId;

  const LocationScreen({Key? key, required this.groupId}) : super(key: key);

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  Map<String, dynamic>? _groupData;
  List<Map<String, dynamic>> _memberLocations = [];
  bool _isLoading = true;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadData();
    // Set up a timer to refresh location data every 30 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) => _loadData());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    final groupController = ref.read(groupControllerProvider);
    final groupData = await groupController.fetchGroupData(widget.groupId);
    
    // In a real app, you would fetch actual location data from your database
    // Here we're simulating location data for demonstration purposes
    final locations = await _fetchMemberLocations();

    setState(() {
      _groupData = groupData;
      _memberLocations = locations;
      _isLoading = false;
    });
  }

  Future<List<Map<String, dynamic>>> _fetchMemberLocations() async {
    // This would typically be a real database query
    // For demonstration, we're creating mock data
    final groupController = ref.read(groupControllerProvider);
    final user = groupController.getCurrentUser();
    
    if (user == null || _groupData == null) return [];
    
    List<dynamic> members = _groupData!['members'] ?? [];
    List<Map<String, dynamic>> locations = [];
    
    for (var member in members) {
      // For the current user, we would use real location data
      // For partners, we're using mock data
      if (member['uid'] == user.id) {
        locations.add({
          'userId': user.id,
          'name': '${member['firstName']} ${member['lastName']}',
          'profilePic': member['profilePic'],
          'latitude': 37.7749, // Example coordinates (San Francisco)
          'longitude': -122.4194,
          'battery': 85,
          'wifiNetwork': 'Home WiFi',
          'lastActive': DateTime.now().toIso8601String(),
          'isCurrentUser': true,
        });
      } else {
        locations.add({
          'userId': member['uid'],
          'name': '${member['firstName']} ${member['lastName']}',
          'profilePic': member['profilePic'],
          'latitude': 37.7833, // Slightly different coordinates
          'longitude': -122.4167,
          'battery': 62,
          'wifiNetwork': 'Work WiFi',
          'lastActive': DateTime.now().subtract(const Duration(minutes: 15)).toIso8601String(),
          'isCurrentUser': false,
        });
      }
    }
    
    return locations;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Sharing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _memberLocations.isEmpty
              ? _buildEmptyState()
              : _buildLocationContent(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_off, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'No location data available',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Invite your partner to share locations',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              final groupController = ref.read(groupControllerProvider);
              groupController.shareGroupInvite(
                widget.groupId,
                _groupData?['relationshipName'] ?? 'Our Relationship',
              );
            },
            icon: const Icon(Icons.share),
            label: const Text('Invite Partner'),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationContent() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // In a real app, this would be a map widget showing all member locations
            _buildMapPlaceholder(),
            const SizedBox(height: 24),
            ..._memberLocations.map((location) => _buildLocationCard(location)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildMapPlaceholder() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.map, size: 48, color: Colors.grey),
            const SizedBox(height: 8),
            Text(
              'Map View',
              style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'In a real app, this would be a map showing all locations',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard(Map<String, dynamic> location) {
    final bool isCurrentUser = location['isCurrentUser'] ?? false;
    final String name = location['name'] ?? 'Unknown';
    final String profilePic = location['profilePic'] ?? '';
    final int battery = location['battery'] ?? 0;
    final String wifiNetwork = location['wifiNetwork'] ?? 'Unknown';
    final String lastActive = location['lastActive'] ?? DateTime.now().toIso8601String();
    
    final DateTime lastActiveTime = DateTime.parse(lastActive);
    final String formattedLastActive = DateFormat('h:mm a').format(lastActiveTime);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: NetworkImage(profilePic),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCurrentUser ? 'You' : name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Last active: $formattedLastActive',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ),
                ),
                _buildBatteryIndicator(battery),
              ],
            ),
            const SizedBox(height: 16),
            _buildLocationDetails(location),
            const SizedBox(height: 16),
            _buildNetworkInfo(wifiNetwork),
            if (!isCurrentUser) ...[
              const SizedBox(height: 16),
              _buildActionButtons(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBatteryIndicator(int batteryLevel) {
    Color batteryColor;
    IconData batteryIcon;
    
    if (batteryLevel > 80) {
      batteryColor = Colors.green;
      batteryIcon = Icons.battery_full;
    } else if (batteryLevel > 50) {
      batteryColor = Colors.orange;
      batteryIcon = Icons.battery_5_bar;
    } else if (batteryLevel > 20) {
      batteryColor = Colors.orange;
      batteryIcon = Icons.battery_3_bar;
    } else {
      batteryColor = Colors.red;
      batteryIcon = Icons.battery_1_bar;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: batteryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(batteryIcon, size: 16, color: batteryColor),
          const SizedBox(width: 4),
          Text(
            '$batteryLevel%',
            style: TextStyle(
              color: batteryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationDetails(Map<String, dynamic> location) {
    // In a real app, you would use the coordinates to show a meaningful address
    // For demonstration, we're using placeholder text
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.location_on, color: Colors.blue, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                location['isCurrentUser'] ? 'Your Location' : '${location['name']}\'s Location',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              const Text(
                '123 Main Street, San Francisco, CA',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNetworkInfo(String network) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.purple.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.wifi, color: Colors.purple, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Network',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              Text(
                network,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildActionButton(
          'Call',
          Icons.call,
          Colors.green,
          () {
            // Implement call functionality
          },
        ),
        _buildActionButton(
          'Message',
          Icons.message,
          Colors.blue,
          () {
            // Implement message functionality
          },
        ),
        _buildActionButton(
          'Directions',
          Icons.directions,
          Colors.orange,
          () {
            // Implement directions functionality
          },
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: onPressed,
          icon: Icon(icon, color: color),
        ),
        Text(
          label,
          style: TextStyle(color: color, fontSize: 12),
        ),
      ],
    );
  }
}
