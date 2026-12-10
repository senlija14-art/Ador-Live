
import 'package:flutter/material.dart';

import '../models/room_model.dart';
import '../services/firebase_service.dart';
import '../widgets/room_card.dart';
import 'live_room_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String userId = 'ador_user_100001';
  static const String userName = 'Ador User';

  String selectedCategory = 'All';
  int selectedTab = 0;

  final List<String> categories = [
    'All',
    'South Asia',
    'Southeast Asia',
    'Middle East',
    'Europe',
    'Others',
  ];

  Future<void> _createRoom() async {
    final titleController = TextEditingController();
    bool isCreating = false;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Create Live Room'),
              content: TextField(
                controller: titleController,
                maxLength: 35,
                decoration: const InputDecoration(
                  labelText: 'Room name',
                  hintText: 'Enter your room name',
                  prefixIcon: Icon(Icons.meeting_room),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isCreating
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isCreating
                      ? null
                      : () async {
                          final title = titleController.text.trim();

                          if (title.isEmpty) return;

                          setDialogState(() => isCreating = true);

                          try {
                            final roomId =
                                await FirebaseService.instance.createRoom(
                              title: title,
                              hostId: userId,
                              hostName: userName,
                            );

                            if (!mounted) return;

                            Navigator.pop(dialogContext);

                            final room =
                                await FirebaseService.instance.getRoom(roomId);

                            if (room == null || !mounted) return;

                            Navigator.push(
                              this.context,
                              MaterialPageRoute(
                                builder: (_) => LiveRoomScreen(
                                  room: room,
                                  isHost: true,
                                ),
                              ),
                            );
                          } catch (e) {
                            setDialogState(() => isCreating = false);

                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text('Could not create room: $e'),
                              ),
                            );
                          }
                        },
                  child: isCreating
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
  }

  void _openRoom(RoomModel room) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LiveRoomScreen(
          room: room,
          isHost: room.hostId == userId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 15, 18, 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.graphic_eq,
                      color: Color(0xFF7137C8),
                      size: 32,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Ador Live',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF35145F),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _createRoom,
                      icon: const Icon(
                        Icons.add_circle,
                        color: Color(0xFF7137C8),
                        size: 30,
                      ),
                      tooltip: 'Create Room',
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.account_circle,
                        color: Color(0xFF7137C8),
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Main banner
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF7137C8),
                        Color(0xFF35145F),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome to Ador Live',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'Meet new friends and enjoy live voice chat.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton.icon(
                        onPressed: _createRoom,
                        icon: const Icon(Icons.add),
                        label: const Text('Create Your Room'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: const Color(0xFF35145F),
                          backgroundColor: const Color(0xFFFFC857),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Category selector
            SliverToBoxAdapter(
              child: SizedBox(
                height: 62,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final selected = selectedCategory == category;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: selected,
                        selectedColor: const Color(0xFF7137C8),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) {
                          setState(() => selectedCategory = category);
                        },
                      ),
                    );
                  },
                ),
              ),
            ),

            // Live rooms heading
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Live Voice Rooms',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF35145F),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _createRoom,
                      child: const Text('Create Room'),
                    ),
                  ],
                ),
              ),
            ),

            // Firebase live rooms
            StreamBuilder<List<RoomModel>>(
              stream: FirebaseService.instance.liveRoomsStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Could not load rooms.\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(35),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  );
                }

                final rooms = snapshot.data ?? [];

                final filteredRooms = selectedCategory == 'All'
                    ? rooms
                    : rooms.where((room) {
                        return room.country == selectedCategory;
                      }).toList();

                if (filteredRooms.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.mic_none,
                            size: 55,
                            color: Color(0xFFB69BD8),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'No live rooms yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text('Create a room and invite your friends.'),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _createRoom,
                            child: const Text('Create First Room'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final room = filteredRooms[index];

                        return RoomCard(
                          room: room,
                          onTap: () => _openRoom(room),
                        );
                      },
                      childCount: filteredRooms.length,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 10,
                      mainAxisExtent: 205,
                    ),
                  ),
                );
              },
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 25),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedTab,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF7137C8),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() => selectedTab = index);

          if (index == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_esports),
            label: 'Game',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Discover',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message),
            label: 'Message',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
