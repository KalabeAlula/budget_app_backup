import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budget_app/features/groups/presentation/controllers/group_controller.dart';
import 'package:intl/intl.dart';

class DiaryScreen extends ConsumerStatefulWidget {
  final String groupId;

  const DiaryScreen({Key? key, required this.groupId}) : super(key: key);

  @override
  ConsumerState<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends ConsumerState<DiaryScreen> {
  List<Map<String, dynamic>> _diaryEntries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDiaryEntries();
  }

  Future<void> _loadDiaryEntries() async {
    setState(() {
      _isLoading = true;
    });

    final groupController = ref.read(groupControllerProvider);
    final entries = await groupController.getDiaryEntries(widget.groupId);

    setState(() {
      _diaryEntries = entries;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Our Diary'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _diaryEntries.isEmpty
              ? _buildEmptyState()
              : _buildDiaryList(),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddEntryDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.book, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'Your diary is empty',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Start capturing your special moments together',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddEntryDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add First Entry'),
          ),
        ],
      ),
    );
  }

  Widget _buildDiaryList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _diaryEntries.length,
      itemBuilder: (context, index) {
        final entry = _diaryEntries[index];
        return _buildDiaryCard(entry);
      },
    );
  }

  Widget _buildDiaryCard(Map<String, dynamic> entry) {
    final DateTime createdAt = DateTime.parse(entry['createdAt']);
    final String formattedDate = DateFormat('MMM d, yyyy • h:mm a').format(createdAt);
    final bool isPrivate = entry['isPrivate'] ?? false;
    final String mood = entry['mood'] ?? 'neutral';
    final List<dynamic> images = entry['images'] ?? [];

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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formattedDate,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                if (isPrivate)
                  const Icon(Icons.lock, size: 16, color: Colors.grey),
              ],
            ),
            const SizedBox(height: 8),
            if (images.isNotEmpty)
              Container(
                height: 200,
                margin: const EdgeInsets.only(bottom: 16),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 200,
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
              entry['content'] ?? '',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildMoodIndicator(mood),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.favorite_border),
                  onPressed: () {
                    // Implement like functionality
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.comment_outlined),
                  onPressed: () {
                    // Implement comment functionality
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodIndicator(String mood) {
    IconData moodIcon;
    Color moodColor;

    switch (mood.toLowerCase()) {
      case 'happy':
        moodIcon = Icons.sentiment_very_satisfied;
        moodColor = Colors.green;
        break;
      case 'sad':
        moodIcon = Icons.sentiment_very_dissatisfied;
        moodColor = Colors.blue;
        break;
      case 'angry':
        moodIcon = Icons.sentiment_very_dissatisfied;
        moodColor = Colors.red;
        break;
      case 'excited':
        moodIcon = Icons.sentiment_very_satisfied;
        moodColor = Colors.orange;
        break;
      case 'loved':
        moodIcon = Icons.favorite;
        moodColor = Colors.pink;
        break;
      default:
        moodIcon = Icons.sentiment_neutral;
        moodColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: moodColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(moodIcon, size: 16, color: moodColor),
          const SizedBox(width: 4),
          Text(
            mood,
            style: TextStyle(color: moodColor),
          ),
        ],
      ),
    );
  }

  void _showAddEntryDialog() {
    final TextEditingController contentController = TextEditingController();
    String selectedMood = 'happy';
    bool isPrivate = false;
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
                    'New Diary Entry',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: contentController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText: 'What\'s on your mind?',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'How are you feeling?',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildMoodSelector('happy', 'Happy', Icons.sentiment_very_satisfied, Colors.green, selectedMood, (mood) {
                          setState(() {
                            selectedMood = mood;
                          });
                        }),
                        _buildMoodSelector('sad', 'Sad', Icons.sentiment_very_dissatisfied, Colors.blue, selectedMood, (mood) {
                          setState(() {
                            selectedMood = mood;
                          });
                        }),
                        _buildMoodSelector('angry', 'Angry', Icons.mood_bad, Colors.red, selectedMood, (mood) {
                          setState(() {
                            selectedMood = mood;
                          });
                        }),
                        _buildMoodSelector('excited', 'Excited', Icons.sentiment_very_satisfied, Colors.orange, selectedMood, (mood) {
                          setState(() {
                            selectedMood = mood;
                          });
                        }),
                        _buildMoodSelector('loved', 'Loved', Icons.favorite, Colors.pink, selectedMood, (mood) {
                          setState(() {
                            selectedMood = mood;
                          });
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CheckboxListTile(
                          title: const Text('Private Entry'),
                          value: isPrivate,
                          onChanged: (value) {
                            setState(() {
                              isPrivate = value ?? false;
                            });
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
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
                          await groupController.createDiaryEntry(
                            widget.groupId,
                            contentController.text,
                            selectedMood,
                            images,
                            isPrivate,
                          );
                          Navigator.pop(context);
                          _loadDiaryEntries();
                        }
                      },
                      child: const Text('Save Entry'),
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

  Widget _buildMoodSelector(
    String value,
    String label,
    IconData icon,
    Color color,
    String selectedMood,
    Function(String) onSelected,
  ) {
    final isSelected = value == selectedMood;
    return GestureDetector(
      onTap: () => onSelected(value),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
