
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

const Color purple = Color(0xFF7028D8);
const Color deepPurple = Color(0xFF49129B);
const Color lightPurple = Color(0xFFF2EAFE);
const Color softPurple = Color(0xFFE8D8FF);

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
        scaffoldBackgroundColor: const Color(0xFFFAF8FF),
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFAF8FF),
          foregroundColor: deepPurple,
        ),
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
            body: Center(child: CircularProgressIndicator(color: purple)),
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

      final GoogleSignInAccount googleUser =
          await GoogleSignIn.instance.authenticate();

      final GoogleSignInAuthentication googleAuth =
          googleUser.authentication;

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
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.graphic_eq, size: 90, color: Colors.white),
              const SizedBox(height: 18),
              const Text(
                'Ador Live',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Connect • Talk • Make Friends',
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
              const SizedBox(height: 55),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 35),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: loading ? null : signInWithGoogle,
                    icon: const Icon(Icons.login),
                    label: Text(
                      loading ? 'Please wait...' : 'Continue with Google',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: deepPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int topTab = 1;
  int bottomTab = 0;
  int regionTab = 0;

  final List<String> topTabs = ['Following', 'Party', 'Live'];
  final List<String> regions = [
    'All',
    'South Asia',
    'Southeast Asia',
    'Middle East',
    'Europe',
    'Others',
  ];

  final List<Map<String, dynamic>> rooms = [
    {
      'name': 'Friendly Voice Chat',
      'host': 'Ador Host',
      'country': 'Bangladesh',
      'users': '128',
      'color': Color(0xFF8D5BE8),
      'icon': Icons.mic,
    },
    {
      'name': 'Music & Friendship',
      'host': 'Voice Star',
      'country': 'India',
      'users': '86',
      'color': Color(0xFF7540C9),
      'icon': Icons.music_note,
    },
    {
      'name': 'Open Talk Room',
      'host': 'Talk Master',
      'country': 'Pakistan',
      'users': '54',
      'color': Color(0xFF9B70E9),
      'icon': Icons.forum,
    },
    {
      'name': 'Night Voice Party',
      'host': 'Night Host',
      'country': 'Bangladesh',
      'users': '72',
      'color': Color(0xFF6230B5),
      'icon': Icons.nightlight_round,
    },
  ];

  void showRoomMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Voice room connection will be added in the next development step.',
        ),
      ),
    );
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
            onPressed: () {},
            icon: const Icon(Icons.search, color: deepPurple),
          ),
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout, color: deepPurple),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top navigation
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: List.generate(topTabs.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 24),
                      child: GestureDetector(
                        onTap: () => setState(() => topTab = index),
                        child: Column(
                          children: [
                            Text(
                              topTabs[index],
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: topTab == index
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: topTab == index
                                    ? deepPurple
                                    : Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (topTab == index)
                              Container(
                                height: 3,
                                width: 30,
                                decoration: BoxDecoration(
                                  color: purple,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 18),

              // Main banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  height: 155,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [deepPurple, purple, Color(0xFFAC7AF1)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text(
                              'Welcome to Ador Live',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Meet new friends and enjoy voice chat!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.graphic_eq,
                        color: Colors.white,
                        size: 65,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Promotional shortcuts
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    promoCard('Create Room', Icons.add_circle, showRoomMessage),
                    const SizedBox(width: 10),
                    promoCard('Voice Party', Icons.headset, showRoomMessage),
                    const SizedBox(width: 10),
                    promoCard('My Profile', Icons.person, () {
                      setState(() => bottomTab = 4);
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // My room and friends
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'My Room & Friends',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: deepPurple,
                      ),
                    ),
                    Text(
                      'See all',
                      style: TextStyle(color: purple),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              SizedBox(
                height: 92,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    friendItem('My Room', Icons.add, true),
                    friendItem('Ador', Icons.person, false),
                    friendItem('Friends', Icons.people, false),
                    friendItem('Music', Icons.music_note, false),
                    friendItem('Party', Icons.headphones, false),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Region selector
              SizedBox(
                height: 42,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: regions.length,
                  itemBuilder: (context, index) {
                    final selected = regionTab == index;
                    return GestureDetector(
                      onTap: () => setState(() => regionTab = index),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? purple : lightPurple,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Text(
                          regions[index],
                          style: TextStyle(
                            color: selected ? Colors.white : deepPurple,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'Live Voice Rooms',
                      style: TextStyle(
                        color: deepPurple,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'View all',
                      style: TextStyle(color: purple),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Room grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: rooms.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (context, index) {
                    final room = rooms[index];
                    return GestureDetector(
                      onTap: showRoomMessage,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(17),
                          boxShadow: [
                            BoxShadow(
                              color: purple.withOpacity(0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: room['color'] as Color,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(17),
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Icon(
                                        room['icon'] as IconData,
                                        size: 58,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Positioned(
                                      top: 9,
                                      left: 9,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Text(
                                          'LIVE',
                                          style: TextStyle(
                                            color: purple,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: 9,
                                      bottom: 9,
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.people,
                                            color: Colors.white,
                                            size: 15,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            room['users'].toString(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    room['name'].toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: deepPurple,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${room['host']} • ${room['country']}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 18),

              if (user != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Logged in: ${user.email ?? user.displayName ?? 'User'}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),

      // Bottom navigation
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: bottomTab,
        onTap: (index) {
          setState(() => bottomTab = index);
          if (index == 4) {
            showRoomMessage();
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: purple,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Discover',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.mail),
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

  Widget promoCard(String title, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 78,
          decoration: BoxDecoration(
            color: lightPurple,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: purple, size: 26),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  color: deepPurple,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget friendItem(String title, IconData icon, bool isAdd) {
    return Padding(
      padding: const EdgeInsets.only(right: 18),
      child: Column(
        children: [
          Container(
            height: 57,
            width: 57,
            decoration: BoxDecoration(
              color: isAdd ? purple : softPurple,
              shape: BoxShape.circle,
              border: Border.all(color: purple, width: 1.5),
            ),
            child: Icon(
              icon,
              color: isAdd ? Colors.white : deepPurple,
              size: 27,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: deepPurple,
            ),
          ),
        ],
      ),
    );
  }
}
