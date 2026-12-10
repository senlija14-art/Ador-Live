
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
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
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [deepPurple, purple, Color(0xFF9B65EC)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.graphic_eq,
                  size: 85, color: Colors.white),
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
            icon: const Icon(Icons.logout, color: deepPurple),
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
                colors: [deepPurple, purple, Color(0xFFAC7AF1)],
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
                      subtitle: Text(
                        '$host • $count members',
                      ),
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

class RoomPage extends StatelessWidget {
  final String roomId;

  const RoomPage({super.key, required this.roomId});

  Future<void> exitRoom(BuildContext context, bool isHost) async {
    try {
      if (isHost) {
        await RoomService.closeRoom(roomId);
      } else {
        await RoomService.leaveRoom(roomId);
      }

      if (context.mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ador Live Room',
          style: TextStyle(
            color: deepPurple,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('rooms')
            .doc(roomId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: purple),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Room not found.'));
          }

          final data = snapshot.data!.data()!;
          final isHost = data['hostId'] == user?.uid;
          final isLive = data['isLive'] == true;
          final members = List<String>.from(data['members'] ?? []);

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [deepPurple, purple],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.graphic_eq,
                        color: Colors.white,
                        size: 65,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        data['title']?.toString() ?? 'Voice Room',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isLive ? 'LIVE ROOM' : 'ROOM CLOSED',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                Text(
                  'Members (${members.length})',
                  style: const TextStyle(
                    color: deepPurple,
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                  ),
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: ListView.builder(
                    itemCount: members.length,
                    itemBuilder: (context, index) {
                      final memberId = members[index];

                      return ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: lightPurple,
                          child: Icon(Icons.person, color: purple),
                        ),
                        title: Text(
                          memberId == data['hostId']
                              ? '${data['hostName']} (Host)'
                              : 'Member ${index + 1}',
                        ),
                      );
                    },
                  ),
                ),

                if (!isLive)
                  const Text(
                    'This room has been closed by the host.',
                    style: TextStyle(color: deepPurple),
                  ),

                if (isLive)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => exitRoom(context, isHost),
                      icon: Icon(
                        isHost ? Icons.stop_circle : Icons.exit_to_app,
                      ),
                      label: Text(
                        isHost ? 'Close Room' : 'Leave Room',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),

                const SizedBox(height: 10),
              ],
            ),
          );
        },
      ),
    );
  }
}
