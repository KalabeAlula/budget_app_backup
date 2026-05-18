import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budget_app/features/groups/presentation/controllers/group_controller.dart';
import 'package:intl/intl.dart';

class PetScreen extends ConsumerStatefulWidget {
  final String groupId;

  const PetScreen({Key? key, required this.groupId}) : super(key: key);

  @override
  ConsumerState<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends ConsumerState<PetScreen> with SingleTickerProviderStateMixin {
  Map<String, dynamic>? _petData;
  bool _isLoading = true;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _loadPetData();
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _animation = Tween<double>(begin: 0.0, end: 10.0).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadPetData() async {
    setState(() {
      _isLoading = true;
    });

    final groupController = ref.read(groupControllerProvider);
    final pet = await groupController.getPet(widget.groupId);

    setState(() {
      _petData = pet;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_petData != null ? '${_petData!['name']}' : 'Our Pet'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _petData == null
              ? _buildCreatePetPrompt()
              : _buildPetContent(),
    );
  }

  Widget _buildCreatePetPrompt() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.pets, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'You don\'t have a pet yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Adopt a virtual pet to raise together',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showCreatePetDialog,
            icon: const Icon(Icons.add),
            label: const Text('Adopt a Pet'),
          ),
        ],
      ),
    );
  }

  Widget _buildPetContent() {
    final petType = _petData!['type'] ?? 'dog';
    final petName = _petData!['name'] ?? 'Buddy';
    final happiness = _petData!['happiness'] ?? 0;
    final health = _petData!['health'] ?? 0;
    final level = _petData!['level'] ?? 1;
    final lastFed = DateTime.parse(_petData!['lastFed'] ?? DateTime.now().toIso8601String());
    final lastGroomed = DateTime.parse(_petData!['lastGroomed'] ?? DateTime.now().toIso8601String());
    
    final now = DateTime.now();
    final hoursSinceLastFed = now.difference(lastFed).inHours;
    final hoursSinceLastGroomed = now.difference(lastGroomed).inHours;
    
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildPetStats(happiness, health, level),
                  const SizedBox(height: 24),
                  _buildPetAvatar(petType),
                  const SizedBox(height: 16),
                  Text(
                    petName,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Level $level ${_getPetTypeLabel(petType)}',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 24),
                  _buildPetStatus(hoursSinceLastFed, hoursSinceLastGroomed),
                  const SizedBox(height: 24),
                  _buildPetHistory(),
                ],
              ),
            ),
          ),
        ),
        _buildActionButtons(),
      ],
    );
  }

  Widget _buildPetStats(int happiness, int health, int level) {
    return Row(
      children: [
        Expanded(
          child: _buildStatIndicator(
            'Happiness',
            happiness,
            Colors.orange,
            Icons.sentiment_very_satisfied,
          ),
        ),
        Expanded(
          child: _buildStatIndicator(
            'Health',
            health,
            Colors.green,
            Icons.favorite,
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(Icons.star, color: Colors.blue),
                const SizedBox(height: 4),
                Text(
                  'Level',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                Text(
                  '$level',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatIndicator(String label, int value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          Text(
            '$value%',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: value / 100,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPetAvatar(String petType) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.amber.withOpacity(0.2),
            ),
            child: Center(
              child: _getPetIcon(petType),
            ),
          ),
        );
      },
    );
  }

  Widget _getPetIcon(String petType) {
    IconData iconData;
    Color iconColor;
    double iconSize = 100;
    
    switch (petType.toLowerCase()) {
      case 'dog':
        iconData = Icons.pets;
        iconColor = Colors.brown;
        break;
      case 'cat':
        iconData = Icons.pets;
        iconColor = Colors.grey;
        break;
      case 'bird':
        iconData = Icons.flutter_dash;
        iconColor = Colors.blue;
        break;
      case 'fish':
        iconData = Icons.water;
        iconColor = Colors.blue;
        break;
      default:
        iconData = Icons.pets;
        iconColor = Colors.brown;
    }
    
    return Icon(
      iconData,
      size: iconSize,
      color: iconColor,
    );
  }

  String _getPetTypeLabel(String petType) {
    switch (petType.toLowerCase()) {
      case 'dog':
        return 'Puppy';
      case 'cat':
        return 'Kitten';
      case 'bird':
        return 'Bird';
      case 'fish':
        return 'Fish';
      default:
        return 'Pet';
    }
  }

  Widget _buildPetStatus(int hoursSinceLastFed, int hoursSinceLastGroomed) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildStatusItem(
              'Last Fed',
              hoursSinceLastFed > 6 ? 'Hungry' : 'Well Fed',
              hoursSinceLastFed > 6 ? Icons.sentiment_dissatisfied : Icons.sentiment_satisfied,
              hoursSinceLastFed > 6 ? Colors.orange : Colors.green,
              '$hoursSinceLastFed hours ago',
            ),
            const Divider(),
            _buildStatusItem(
              'Last Groomed',
              hoursSinceLastGroomed > 12 ? 'Needs Grooming' : 'Clean',
              hoursSinceLastGroomed > 12 ? Icons.cleaning_services : Icons.check_circle,
              hoursSinceLastGroomed > 12 ? Colors.orange : Colors.green,
              '$hoursSinceLastGroomed hours ago',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem(
    String label,
    String status,
    IconData icon,
    Color color,
    String timeAgo,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              Text(
                status,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Spacer(),
          Text(
            timeAgo,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildPetHistory() {
    // This would typically show a history of interactions with the pet
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Activities',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildHistoryItem(
              'Fed by Partner',
              '2 hours ago',
              Icons.restaurant,
              Colors.orange,
            ),
            _buildHistoryItem(
              'Played with You',
              '5 hours ago',
              Icons.sports_baseball,
              Colors.blue,
            ),
            _buildHistoryItem(
              'Groomed by You',
              '1 day ago',
              Icons.cleaning_services,
              Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(
    String action,
    String timeAgo,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Text(
            action,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Text(
            timeAgo,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildActionButton(
            'Feed',
            Icons.restaurant,
            Colors.orange,
            () => _performPetAction('feed'),
          ),
          _buildActionButton(
            'Play',
            Icons.sports_baseball,
            Colors.blue,
            () => _performPetAction('play'),
          ),
          _buildActionButton(
            'Groom',
            Icons.cleaning_services,
            Colors.purple,
            () => _performPetAction('groom'),
          ),
        ],
      ),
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
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(16),
            backgroundColor: color,
          ),
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Future<void> _performPetAction(String action) async {
    if (_petData == null || _petData!['id'] == null) return;
    
    final groupController = ref.read(groupControllerProvider);
    final petId = _petData!['id'];
    
    setState(() {
      _isLoading = true;
    });
    
    switch (action) {
      case 'feed':
        await groupController.feedPet(petId);
        break;
      case 'play':
        await groupController.playWithPet(petId);
        break;
      case 'groom':
        await groupController.groomPet(petId);
        break;
    }
    
    await _loadPetData();
  }

  void _showCreatePetDialog() {
    final TextEditingController nameController = TextEditingController();
    String selectedType = 'dog';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Adopt a Pet'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Pet Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Pet Type',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(value: 'dog', child: Text('Dog')),
                      DropdownMenuItem(value: 'cat', child: Text('Cat')),
                      DropdownMenuItem(value: 'bird', child: Text('Bird')),
                      DropdownMenuItem(value: 'fish', child: Text('Fish')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedType = value!;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.isNotEmpty) {
                      final groupController = ref.read(groupControllerProvider);
                      await groupController.createPet(
                        widget.groupId,
                        nameController.text,
                        selectedType,
                      );
                      Navigator.pop(context);
                      _loadPetData();
                    }
                  },
                  child: const Text('Adopt'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
