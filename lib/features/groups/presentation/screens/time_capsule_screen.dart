import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budget_app/features/groups/presentation/controllers/group_controller.dart';
import 'package:intl/intl.dart';

class TimeCapsuleScreen extends ConsumerStatefulWidget {
  final String groupId;

  const TimeCapsuleScreen({Key? key, required this.groupId}) : super(key: key);

  @override
  ConsumerState<TimeCapsuleScreen> createState() => _TimeCapsuleScreenState();
}

class _TimeCapsuleScreenState extends ConsumerState<TimeCapsuleScreen> {
  List<Map<String, dynamic>> _capsules = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTimeCapsules();
  }

  Future<void> _loadTimeCapsules() async {
    setState(() {
      _isLoading = true;
    });

    final groupController = ref.read(groupControllerProvider);
    final capsules = await groupController.getTimeCapsules(widget.groupId);

    setState(() {
      _capsules = capsules;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Time Capsules'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _capsules.isEmpty
              ? _buildEmptyState()
              : _buildCapsuleList(),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateCapsuleDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.access_time, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'No time capsules yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Create messages to be opened in the future',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showCreateCapsuleDialog,
            icon: const Icon(Icons.add),
            label: const Text('Create Time Capsule'),
          ),
        ],
      ),
    );
  }

  Widget _buildCapsuleList() {
    // Group capsules by month and year
    final Map<String, List<Map<String, dynamic>>> groupedCapsules = {};
    
    for (var capsule in _capsules) {
      final openDate = DateTime.parse(capsule['openDate']);
      final monthYear = DateFormat('MMMM yyyy').format(openDate);
      
      if (!groupedCapsules.containsKey(monthYear)) {
        groupedCapsules[monthYear] = [];
      }
      
      groupedCapsules[monthYear]!.add(capsule);
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: groupedCapsules.length,
      itemBuilder: (context, index) {
        final monthYear = groupedCapsules.keys.elementAt(index);
        final capsules = groupedCapsules[monthYear]!;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                monthYear,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...capsules.map((capsule) => _buildCapsuleCard(capsule)).toList(),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildCapsuleCard(Map<String, dynamic> capsule) {
    final DateTime openDate = DateTime.parse(capsule['openDate']);
    final DateTime createdAt = DateTime.parse(capsule['createdAt']);
    final String formattedOpenDate = DateFormat('EEEE, MMMM d, yyyy').format(openDate);
    final String formattedCreatedDate = DateFormat('MMM d, yyyy').format(createdAt);
    final bool isOpened = capsule['isOpened'] ?? false;
    final bool canOpen = DateTime.now().isAfter(openDate);
    final List<dynamic> images = capsule['images'] ?? [];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isOpened ? Colors.grey[200] : Colors.purple[50],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Opens on $formattedOpenDate',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isOpened ? Colors.grey[600] : Colors.purple,
                      ),
                    ),
                    _buildCapsuleStatus(isOpened, canOpen),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Created on $formattedCreatedDate',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          if (isOpened || canOpen)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (images.isNotEmpty)
                    Container(
                      height: 150,
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: images.length,
                        itemBuilder: (context, index) {
                          return Container(
                            width: 150,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: NetworkImage(images[index]),
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  Text(
                    capsule['content'] ?? '',
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(
                    Icons.lock,
                    size: 40,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This time capsule is locked until $formattedOpenDate',
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          if (canOpen && !isOpened)
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _openCapsule(capsule['id']),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Open Time Capsule'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCapsuleStatus(bool isOpened, bool canOpen) {
    if (isOpened) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, size: 14, color: Colors.grey[700]),
            const SizedBox(width: 4),
            Text(
              'Opened',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      );
    } else if (canOpen) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.green[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_open, size: 14, color: Colors.green),
            const SizedBox(width: 4),
            Text(
              'Ready to Open',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.green[700],
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.orange[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_clock, size: 14, color: Colors.orange),
            const SizedBox(width: 4),
            Text(
              'Locked',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.orange[700],
              ),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _openCapsule(String capsuleId) async {
    final groupController = ref.read(groupControllerProvider);
    await groupController.openTimeCapsule(capsuleId);
    _loadTimeCapsules();
  }

  void _showCreateCapsuleDialog() {
    final TextEditingController contentController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 30));
    List<String> images = []; // In a real app, you'd implement image picking

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Create Time Capsule',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: contentController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText: 'Write a message to your future selves...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'When should this capsule be opened?',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      DateFormat('EEEE, MMMM d, yyyy').format(selectedDate),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Tap to change date',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now().add(const Duration(days: 1)),
                        lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                      );
                      if (picked != null && picked != selectedDate) {
                        setState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Add Photos',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.photo),
                        onPressed: () {
                          // Implement image picking
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (contentController.text.isNotEmpty) {
                          final groupController = ref.read(groupControllerProvider);
                          await groupController.createTimeCapsule(
                            widget.groupId,
                            contentController.text,
                            images,
                            selectedDate,
                          );
                          Navigator.pop(context);
                          _loadTimeCapsules();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Create Time Capsule'),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
