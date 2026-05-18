import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budget_app/features/groups/presentation/controllers/group_controller.dart';
import 'package:intl/intl.dart';

class RelationshipSettingsScreen extends ConsumerStatefulWidget {
  final String groupId;

  const RelationshipSettingsScreen({Key? key, required this.groupId}) : super(key: key);

  @override
  ConsumerState<RelationshipSettingsScreen> createState() => _RelationshipSettingsScreenState();
}

class _RelationshipSettingsScreenState extends ConsumerState<RelationshipSettingsScreen> {
  Map<String, dynamic>? _groupData;
  bool _isLoading = true;
  final TextEditingController _relationshipNameController = TextEditingController();
  DateTime? _anniversaryDate;
  DateTime? _firstMeetDate;

  @override
  void initState() {
    super.initState();
    _loadGroupData();
  }

  @override
  void dispose() {
    _relationshipNameController.dispose();
    super.dispose();
  }

  Future<void> _loadGroupData() async {
    setState(() {
      _isLoading = true;
    });

    final groupController = ref.read(groupControllerProvider);
    final groupData = await groupController.fetchGroupData(widget.groupId);

    if (groupData != null) {
      _relationshipNameController.text = groupData['relationshipName'] ?? 'Our Relationship';
      
      if (groupData['anniversaryDate'] != null) {
        _anniversaryDate = DateTime.parse(groupData['anniversaryDate']);
      }
      
      if (groupData['firstMeetDate'] != null) {
        _firstMeetDate = DateTime.parse(groupData['firstMeetDate']);
      }
    }

    setState(() {
      _groupData = groupData;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Relationship Settings'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildSettingsForm(),
    );
  }

  Widget _buildSettingsForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Relationship Name'),
          TextField(
            controller: _relationshipNameController,
            decoration: const InputDecoration(
              hintText: 'Enter a name for your relationship',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Important Dates'),
          _buildDateSelector(
            'Anniversary Date',
            'When do you celebrate your anniversary?',
            _anniversaryDate,
            (date) {
              setState(() {
                _anniversaryDate = date;
              });
            },
          ),
          const SizedBox(height: 16),
          _buildDateSelector(
            'First Met Date',
            'When did you first meet?',
            _firstMeetDate,
            (date) {
              setState(() {
                _firstMeetDate = date;
              });
            },
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Members'),
          _buildMembersList(),
          const SizedBox(height: 24),
          _buildSectionTitle('Sharing Options'),
          _buildSharingOptions(),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveSettings,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Save Settings'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDateSelector(
    String title,
    String subtitle,
    DateTime? selectedDate,
    Function(DateTime) onDateSelected,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(title),
        subtitle: Text(
          selectedDate != null
              ? DateFormat('MMMM d, yyyy').format(selectedDate)
              : subtitle,
          style: TextStyle(
            color: selectedDate != null ? Colors.black : Colors.grey[600],
          ),
        ),
        trailing: const Icon(Icons.calendar_today),
        onTap: () async {
          final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: selectedDate ?? DateTime.now(),
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
          );
          if (picked != null) {
            onDateSelected(picked);
          }
        },
      ),
    );
  }

  Widget _buildMembersList() {
    final List<dynamic> members = _groupData?['members'] ?? [];
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ...members.map((member) => _buildMemberItem(member)).toList(),
            if (members.length < 2)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.grey[200],
                  child: const Icon(Icons.person_add, color: Colors.grey),
                ),
                title: const Text('Invite Partner'),
                onTap: _invitePartner,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberItem(Map<String, dynamic> member) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: NetworkImage(member['profilePic']),
      ),
      title: Text('${member['firstName']} ${member['lastName']}'),
      subtitle: Text(
        member['uid'] == _groupData?['createdBy'] ? 'Creator' : 'Partner',
        style: TextStyle(color: Colors.grey[600]),
      ),
    );
  }

  Widget _buildSharingOptions() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Share Location'),
              subtitle: const Text('Allow your partner to see your location'),
              value: true, // Would be stored in the database in a real app
              onChanged: (value) {
                // Update sharing preferences
              },
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Share Battery Status'),
              subtitle: const Text('Allow your partner to see your battery level'),
              value: true, // Would be stored in the database in a real app
              onChanged: (value) {
                // Update sharing preferences
              },
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Share Network Info'),
              subtitle: const Text('Allow your partner to see your network status'),
              value: true, // Would be stored in the database in a real app
              onChanged: (value) {
                // Update sharing preferences
              },
            ),
          ],
        ),
      ),
    );
  }

  void _invitePartner() async {
    final groupController = ref.read(groupControllerProvider);
    await groupController.shareGroupInvite(
      widget.groupId,
      _relationshipNameController.text,
    );
  }

  Future<void> _saveSettings() async {
    final groupController = ref.read(groupControllerProvider);
    
    await groupController.updateRelationshipSettings(
      widget.groupId,
      _relationshipNameController.text,
      _anniversaryDate?.toIso8601String(),
      _firstMeetDate?.toIso8601String(),
    );
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings saved successfully')),
    );
  }
}
