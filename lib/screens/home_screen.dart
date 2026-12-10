
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/auth_service.dart';
import '../services/room_service.dart';
import 'login_screen.dart';
import 'voice_room_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _creatingRoom = false;

  Future<void> _createRoom() async {
    final user = AuthService.currentUser;

    if (user == null) return;

    final controller = TextEditingController();

    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AdorTheme.surface,
        title: const Text('নতুন ভয়েস রুম'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 35,
          decoration: const InputDecoration(
            hintText: 'রুমের নাম লিখুন',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isNotEmpty) {
                Navigator.pop(dialogContext, value);
              }
            },
            child: const Text('রুম তৈরি'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (title == null || title.trim().isEmpty || !mounted) return;

    setState(() => _creatingRoom = true);

    try {
      final roomId = await RoomService.createRoom(
        title: title,
        hostId: user.uid,
        hostName: user.displayName ?? 'Ador Host',
      );

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VoiceRoomScreen(
            roomId: roomId,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('রুম তৈরি হয়নি: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _creatingRoom = false);
      }
    }
  }

  Future<void> _joinRoom(String roomId) async {
    final user = AuthService.currentUser;

    if (user == null) return;

    try {
      await RoomService.joinRoom(
        roomId: roomId,
        userId: user.uid,
      );

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VoiceRoomScreen(
            roomId: roomId,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('রুমে যোগ দেওয়া যায়নি: $error')),
        );
      }
    }
  }

  Future<void> _logout() async {
    await AuthService.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ADOR LIVE',
          style: TextStyle(
            color: AdorTheme.secondary,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _logout,
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF7444C8),
                    Color(0xFF34204F),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: AdorTheme.secondary,
                    backgroundImage: user?.photoURL != null
                        ? NetworkImage(user!.photoURL!)
                        : null,
                    child: user?.photoURL == null
                        ? const Icon(
                            Icons.person,
                            color: Colors.black,
                            size: 30,
                          )
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'স্বাগতম Ador Live-এ',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          user?.displayName ?? 'Ador User',
                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.graphic_eq,
                    color: AdorTheme.secondary,
                    size: 34,
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _creatingRoom ? null : _createRoom,
                  icon: const Icon(Icons.add_circle_outline),
                  label: Text(
                    _creatingRoom ? 'তৈরি হচ্ছে...' : 'নতুন ভয়েস রুম তৈরি করুন',
                  ),
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(18, 24, 18, 12),
              child: Row(
                children: [
                  Icon(
                    Icons.mic,
                    color: AdorTheme.secondary,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'লাইভ ভয়েস রুম',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: StreamBuilder<
                  QuerySnapshot<Map<String, dynamic>>>(
                stream: RoomService.watchLiveRooms(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('রুম লোড করা যায়নি।'),
                    );
                  }

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final rooms = snapshot.data?.docs ?? [];

                  if (rooms.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.headset_mic_outlined,
                            size: 55,
                            color: AdorTheme.secondary,
                          ),
                          SizedBox(height: 12),
                          Text('এখনো কোনো লাইভ রুম নেই।'),
                          SizedBox(height: 6),
                          Text(
                            'প্রথম রুমটি তুমি তৈরি করতে পারো!',
                            style: TextStyle(
                              color: AdorTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: rooms.length,
                    itemBuilder: (context, index) {
                      final room = rooms[index].data();

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: Container(
                            height: 50,
                            width: 50,
                            decoration: BoxDecoration(
                              color: AdorTheme.primary.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.graphic_eq,
                              color: AdorTheme.secondary,
                              size: 28,
                            ),
                          ),
                          title: Text(
                            room['title'] ?? 'Ador Voice Room',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${room['hostName'] ?? 'Host'} • '
                            '${room['memberCount'] ?? 0} জন সদস্য',
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 17,
                          ),
                          onTap: () => _joinRoom(rooms[index].id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
