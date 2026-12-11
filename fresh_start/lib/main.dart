
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ador_home_page.dart';

import 'room_service.dart';

const Color purple = Color(0xFF7028D8);
const Color deepPurple = Color(0xFF49129B);
const Color lightPurple = Color(0xFFF2EAFE);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const AdorLiveApp());
}

class AdorLiveApp extends StatelessWidget {
  const AdorLiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ador Live',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
        scaffoldBackgroundColor: const Color(0xFFFAF8FF),
      ),
      home: const AuthGate(),
    );
  }
}

// ================= AUTH GATE =================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: purple),
            ),
          );
        }

        if (snapshot.data != null) {
          return const HomeScreen();
        }

        return const LoginScreen();
      },
    );
  }
}

// ================= LOGIN SCREEN =================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool loading = false;

  Future<void> signInWithGoogle() async {
    setState(() => loading = true);

    try {
      await GoogleSignIn.instance.initialize();

      final googleUser =
          await GoogleSignIn.instance.authenticate();

      final googleAuth = googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              deepPurple,
              purple,
              Color(0xFF9B65EC),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.graphic_eq,
                size: 85,
                color: Colors.white,
              ),
              const SizedBox(height: 20),
              const Text(
                'Ador Live',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: loading ? null : signInWithGoogle,
                icon: const Icon(Icons.login),
                label: Text(
                  loading ? 'Please wait...' : 'Continue with Google',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================= HOME SCREEN =================

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> createNewRoom(BuildContext context) async {
    final controller = TextEditingController();

    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create Voice Room'),
          content: TextField(
            controller: controller,
            maxLength: 40,
            decoration: const InputDecoration(
              hintText: 'Enter room name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  controller.text.trim(),
                );
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (title == null || title.trim().isEmpty) return;

    try {
      final roomId = await RoomService.createRoom(title);

      if (!context.mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomPage(roomId: roomId),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> openRoom(
    BuildContext context,
    String roomId,
  ) async {
    try {
      await RoomService.joinRoom(roomId);

      if (!context.mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomPage(roomId: roomId),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> logout() async {
    await GoogleSignIn.instance.signOut();
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ador Live',
          style: TextStyle(
            color: deepPurple,
            fontWeight: FontWeight.bold,
            fontSize: 25,
          ),
        ),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(
              Icons.logout,
              color: deepPurple,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  deepPurple,
                  purple,
                  Color(0xFFAC7AF1),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome to Ador Live',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user?.displayName ?? 'Welcome Friend',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () => createNewRoom(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Create Room'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: deepPurple,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Live Voice Rooms',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: deepPurple,
            ),
          ),
          const SizedBox(height: 15),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: RoomService.watchLiveRooms(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Text(
                  'Could not load rooms. Please try again.',
                );
              }

              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: purple),
                );
              }

              final rooms = snapshot.data?.docs ?? [];

              if (rooms.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: lightPurple,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.headset,
                        size: 45,
                        color: purple,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No live rooms yet',
                        style: TextStyle(
                          color: deepPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('Create the first room!'),
                    ],
                  ),
                );
              }

              return Column(
                children: rooms.map((room) {
                  final data = room.data();

                  final title =
                      data['title']?.toString() ?? 'Voice Room';
                  final host =
                      data['hostName']?.toString() ?? 'Host';
                  final count = data['memberCount'] ?? 0;

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(13),
                      leading: Container(
                        width: 53,
                        height: 53,
                        decoration: BoxDecoration(
                          color: lightPurple,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.headset_mic,
                          color: purple,
                          size: 30,
                        ),
                      ),
                      title: Text(
                        title,
                        style: const TextStyle(
                          color: deepPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text('$host • $count members'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        color: purple,
                        size: 18,
                      ),
                      onTap: () => openRoom(context, room.id),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ================= VOICE ROOM SCREEN =================

class RoomPage extends StatefulWidget {
  final String roomId;

  const RoomPage({super.key, required this.roomId});

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  static const Color background = Color(0xFF160B27);
  static const Color panel = Color(0xFF28143F);
  static const Color roomPurple = Color(0xFF7028D8);
  static const Color light = Color(0xFFDCC5FF);

  String selectedTab = 'All';
  int? selectedSeat;
  bool speakerOn = true;
  String? localMessage;

  void showInfo(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> exitRoom(bool isHost) async {
    try {
      if (isHost) {
        await RoomService.closeRoom(widget.roomId);
      } else {
        await RoomService.leaveRoom(widget.roomId);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        showInfo(e.toString());
      }
    }
  }

  Future<void> openChat() async {
    final controller = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Room Message'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Write a message...',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final message = controller.text.trim();

                if (message.isNotEmpty) {
                  setState(() => localMessage = message);
                }

                Navigator.pop(dialogContext);
              },
              child: const Text('Send'),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  void openGifts() {
    final gifts = [
      ['🌹', 'Rose'],
      ['❤️', 'Love'],
      ['🎁', 'Gift'],
      ['🎂', 'Cake'],
      ['🧸', 'Teddy'],
      ['💎', 'Diamond'],
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: panel,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: GridView.count(
              crossAxisCount: 3,
              children: gifts.map((gift) {
                return InkWell(
                  onTap: () {
                    Navigator.pop(sheetContext);
                    showInfo(
                      '${gift[1]} selected. Gift sending is not connected yet.',
                    );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        gift[0],
                        style: const TextStyle(fontSize: 35),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        gift[1],
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  void openMore() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: panel,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.campaign,
                  color: light,
                ),
                title: const Text(
                  'Room Announcement',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showInfo('Announcement settings will be added next.');
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.people,
                  color: light,
                ),
                title: const Text(
                  'Room Members',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showInfo('Member management will be added next.');
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.settings,
                  color: light,
                ),
                title: const Text(
                  'Room Settings',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showInfo('Room settings will be added next.');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Microphone seat design
  Widget buildSeat(int number) {
    final selected = selectedSeat == number;

    return InkWell(
      onTap: () {
        setState(() {
          selectedSeat = selected ? null : number;
        });

        showInfo(
          selected
              ? 'Seat $number deselected.'
              : 'Seat $number selected. Seat joining will be connected next.',
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected
                  ? roomPurple
                  : const Color(0xFF38284A),
              border: Border.all(
                color: selected ? light : Colors.white30,
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.mic_none,
              color: selected ? Colors.white : Colors.white70,
              size: 25,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '$number',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // All / Message / Gift tabs
  Widget buildRoomTab(String name) {
    final active = selectedTab == name;

    return InkWell(
      onTap: () {
        setState(() => selectedTab = name);
      },
      child: Padding(
        padding: const EdgeInsets.only(
          right: 23,
          top: 12,
          bottom: 12,
        ),
        child: Column(
          children: [
            Text(
              name,
              style: TextStyle(
                color: active ? Colors.white : Colors.white60,
                fontSize: 17,
                fontWeight:
                    active ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            const SizedBox(height: 5),
            Container(
              height: 3,
              width: 25,
              decoration: BoxDecoration(
                color: active ? light : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTabContent() {
    if (selectedTab == 'Message') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          localMessage ?? 'No messages yet. Say Hi to everyone!',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
          ),
        ),
      );
    }

    if (selectedTab == 'Gift') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Center(
          child: Text(
            '🌹     ❤️     🎁     🎂     🧸     💎',
            style: TextStyle(fontSize: 25),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.campaign,
            color: light,
            size: 28,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Welcome to the room! Please respect each other and chat kindly.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget bottomButton(
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool active = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: active ? roomPurple : const Color(0xFF38284A),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 25,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('rooms')
              .doc(widget.roomId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: light),
              );
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(
                child: Text(
                  'Room not found',
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            final data = snapshot.data!.data()!;
            final isHost = data['hostId'] == user?.uid;
            final isLive = data['isLive'] == true;
            final name = user?.displayName ?? 'Ador User';
            final photo = user?.photoURL;
            final uid = user?.uid ?? '';
            final roomTitle =
                data['title']?.toString() ?? 'Ador Live Room';

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(
                      children: [
                        // Profile, ID, announcement and exit
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: Colors.white12,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 25,
                                      backgroundColor: roomPurple,
                                      backgroundImage:
                                          photo != null && photo.isNotEmpty
                                              ? NetworkImage(photo)
                                              : null,
                                      child: photo == null || photo.isEmpty
                                          ? const Icon(
                                              Icons.person,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            'ID: ${uid.length > 8 ? uid.substring(0, 8) : uid}',
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => showInfo(
                                        'Room: $roomTitle',
                                      ),
                                      icon: const Icon(
                                        Icons.assignment_outlined,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => exitRoom(isHost),
                              icon: const Icon(
                                Icons.power_settings_new,
                                color: Colors.white,
                                size: 35,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 23),

                        // Trophy and score
                        Row(
                          children: [
                            const Icon(
                              Icons.emoji_events,
                              color: light,
                              size: 27,
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              '0',
                              style: TextStyle(
                                color: light,
                                fontSize: 20,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 17,
                                vertical: 10,
                              ),
                              decoration: const BoxDecoration(
                                color: Colors.white24,
                                shape: BoxShape.circle,
                              ),
                              child: const Text(
                                '0',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // 30 seats, six columns
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: 30,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 6,
                            childAspectRatio: 0.85,
                          ),
                          itemBuilder: (context, index) {
                            return buildSeat(index + 1);
                          },
                        ),

                        const SizedBox(height: 8),

                        // Tabs
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              buildRoomTab('All'),
                              buildRoomTab('Message'),
                              buildRoomTab('Gift'),
                            ],
                          ),
                        ),

                        buildTabContent(),

                        const SizedBox(height: 14),

                        // Room Announcement
                        Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            onTap: () => showInfo(
                              'Room Announcement: $roomTitle',
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white12,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.assignment_outlined,
                                    color: Colors.white70,
                                    size: 18,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Room Announcement',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        if (!isLive)
                          const Padding(
                            padding: EdgeInsets.all(15),
                            child: Text(
                              'This room has been closed.',
                              style: TextStyle(color: light),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Bottom controls
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 15),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1D1030),
                    border: Border(
                      top: BorderSide(color: Colors.white12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () => showInfo('Hi!'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF38284A),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.sentiment_satisfied_alt,
                                color: Colors.white,
                                size: 24,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Hi',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                      bottomButton(
                        Icons.chat_bubble,
                        'Chat',
                        openChat,
                      ),
                      bottomButton(
                        Icons.sports_esports,
                        'Game',
                        () => showInfo('Game section will be added next.'),
                      ),
                      bottomButton(
                        Icons.card_giftcard,
                        'Gift',
                        openGifts,
                        active: true,
                      ),
                      bottomButton(
                        speakerOn
                            ? Icons.volume_up
                            : Icons.volume_off,
                        'Speaker',
                        () {
                          setState(() => speakerOn = !speakerOn);
                        },
                        active: speakerOn,
                      ),
                      bottomButton(
                        Icons.apps,
                        'More',
                        openMore,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
