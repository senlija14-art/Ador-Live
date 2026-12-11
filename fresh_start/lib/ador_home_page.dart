
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'room_service.dart';

const Color adorBackground = Color(0xFF10091D);
const Color adorSurface = Color(0xFF211333);
const Color adorPurple = Color(0xFF8B42E8);
const Color adorLightPurple = Color(0xFFBD82FF);
const Color adorText = Colors.white;
const Color adorMuted = Color(0xFFB9A9CA);

class AdorHomePage extends StatefulWidget {
  const AdorHomePage({super.key});

  @override
  State<AdorHomePage> createState() => _AdorHomePageState();
}

class _AdorHomePageState extends State<AdorHomePage> {
  int selectedTop = 1;
  int selectedCategory = 0;
  int selectedBottom = 0;

  final List<String> topTabs = [
    'Following',
    'Party',
    'Live',
  ];

  final List<String> categories = [
    'All',
    'Bangladesh',
    'South Asia',
    'Southeast Asia',
    'Latin',
    'Others',
  ];

  final List<Map<String, dynamic>> promoItems = [
    {
      'title': 'Ador Live',
      'subtitle': 'Welcome to Ador',
      'icon': Icons.favorite,
    },
    {
      'title': 'Voice Party',
      'subtitle': 'Meet New Friends',
      'icon': Icons.mic,
    },
    {
      'title': 'Live Family',
      'subtitle': 'Enjoy Together',
      'icon': Icons.groups,
    },
  ];

  final List<Map<String, dynamic>> sampleRooms = [
    {
      'title': 'Friendly Voice Chat',
      'host': 'Ador Host',
      'country': 'Bangladesh',
      'members': '128',
      'image': 'https://i.pravatar.cc/300?img=12',
    },
    {
      'title': 'Music & Friendship',
      'host': 'Voice Star',
      'country': 'India',
      'members': '86',
      'image': 'https://i.pravatar.cc/300?img=32',
    },
    {
      'title': 'Open Talk Room',
      'host': 'Happy Friend',
      'country': 'Pakistan',
      'members': '54',
      'image': 'https://i.pravatar.cc/300?img=45',
    },
    {
      'title': 'Night Voice Party',
      'host': 'Night Star',
      'country': 'Bangladesh',
      'members': '72',
      'image': 'https://i.pravatar.cc/300?img=47',
    },
  ];

  Future<void> createRoom() async {
    final controller = TextEditingController();

    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: adorSurface,
          title: const Text(
            'Create Your Room',
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: controller,
            maxLength: 40,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Enter room name',
              hintStyle: const TextStyle(color: adorMuted),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: adorLightPurple.withValues(alpha: 0.5),
                ),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: adorLightPurple),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: adorMuted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: adorPurple,
              ),
              onPressed: () {
                final value = controller.text.trim();
                if (value.isNotEmpty) {
                  Navigator.pop(dialogContext, value);
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (!mounted || title == null || title.trim().isEmpty) return;

    try {
      final roomId = await RoomService.createRoom(title.trim());

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdorRoomPage(
            roomId: roomId,
            roomTitle: title.trim(),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      showMessage('Room তৈরি করা যায়নি: $e');
    }
  }

  Future<void> openRoom(
    String roomId,
    String roomTitle,
  ) async {
    try {
      await RoomService.joinRoom(roomId);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdorRoomPage(
            roomId: roomId,
            roomTitle: roomTitle,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      showMessage('Room-এ প্রবেশ করা যায়নি: $e');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: adorPurple,
      ),
    );
  }

  Widget networkImage(
    String url, {
    double? height,
    double? width,
    double radius = 12,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        url,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            height: height,
            width: width,
            color: adorSurface,
            child: const Icon(
              Icons.person,
              color: adorLightPurple,
              size: 35,
            ),
          );
        },
      ),
    );
  }

  Widget promoCard(int index) {
    final item = promoItems[index];

    return Expanded(
      child: Container(
        margin: EdgeInsets.only(
          right: index == 2 ? 0 : 8,
        ),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              adorPurple.withValues(alpha: 0.8),
              const Color(0xFF3D1764),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              item['icon'] as IconData,
              color: Colors.white,
              size: 23,
            ),
            const SizedBox(height: 8),
            Text(
              item['title'] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            Text(
              item['subtitle'] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget friendAvatar(
    String image,
    String name,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 15),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  adorLightPurple,
                  adorPurple,
                ],
              ),
            ),
            child: ClipOval(
              child: Image.network(
                image,
                width: 53,
                height: 53,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return const CircleAvatar(
                    radius: 26,
                    backgroundColor: adorSurface,
                    child: Icon(
                      Icons.person,
                      color: adorLightPurple,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            width: 60,
            child: Text(
              name,
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget roomCard(Map<String, dynamic> room) {
    return GestureDetector(
      onTap: () {
        showMessage(
          'এই Room-টি বর্তমানে নমুনা হিসেবে দেখানো হচ্ছে।',
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: adorSurface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: adorPurple.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  networkImage(
                    room['image'] as String,
                    radius: 14,
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'LIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.people,
                            color: Colors.white,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            room['members'] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room['title'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${room['host']} • ${room['country']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: adorMuted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget liveRooms() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: RoomService.watchLiveRooms(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(15),
            child: Text(
              'Room লোড করা যায়নি।',
              style: TextStyle(color: adorMuted),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: CircularProgressIndicator(
                color: adorLightPurple,
              ),
            ),
          );
        }

        final rooms = snapshot.data?.docs ?? [];

        if (rooms.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(15),
            child: Text(
              'এখনো কোনো Live Room নেই। নিজের Room তৈরি করুন।',
              style: TextStyle(color: adorMuted),
            ),
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rooms.length,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.95,
          ),
          itemBuilder: (context, index) {
            final doc = rooms[index];
            final data = doc.data();

            return GestureDetector(
              onTap: () {
                openRoom(
                  doc.id,
                  data['title']?.toString() ?? 'Ador Room',
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: adorSurface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: adorPurple.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF6427A3),
                              Color(0xFF24113A),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Stack(
                          children: [
                            const Center(
                              child: Icon(
                                Icons.groups,
                                color: Colors.white70,
                                size: 65,
                              ),
                            ),
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: const Text(
                                  'LIVE',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Text(
                                '${data['memberCount'] ?? 0} Members',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(9),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['title']?.toString() ?? 'Ador Room',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Host: ${data['hostName'] ?? 'Unknown'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: adorMuted,
                              fontSize: 10,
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
        );
      },
    );
  }

  Widget sectionTitle(
    String title, {
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 18,
        bottom: 10,
      ),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const Spacer(),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget buildBottomItem(
    IconData icon,
    String label,
    int index,
  ) {
    final selected = selectedBottom == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedBottom = index;
          });

          if (index != 0) {
            showMessage('$label পেজটি পরবর্তী ধাপে তৈরি করা হবে।');
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: selected ? adorLightPurple : adorMuted,
                size: 22,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  color: selected ? adorLightPurple : adorMuted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: adorBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 8),
              child: Row(
                children: [
                  const Text(
                    'ADOR',
                    style: TextStyle(
                      color: adorLightPurple,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      showMessage('Search পরবর্তী ধাপে যুক্ত হবে।');
                    },
                    icon: const Icon(
                      Icons.search,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        selectedBottom = 3;
                      });
                      showMessage('Profile পরবর্তী ধাপে যুক্ত হবে।');
                    },
                    icon: const Icon(
                      Icons.account_circle_outlined,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: List.generate(
                topTabs.length,
                (index) {
                  final selected = selectedTop == index;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedTop = index;
                        });
                      },
                      child: Column(
                        children: [
                          Text(
                            topTabs[index],
                            style: TextStyle(
                              color: selected
                                  ? adorLightPurple
                                  : adorMuted,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 3,
                            width: 45,
                            decoration: BoxDecoration(
                              color: selected
                                  ? adorPurple
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(15, 10, 15, 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 145,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF9B50EC),
                            Color(0xFF3C1765),
                            Color(0xFF1A0D2A),
                          ],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Welcome to Ador Live',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 21,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Meet friends • Talk • Enjoy',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 13),
                          ElevatedButton.icon(
                            onPressed: createRoom,
                            icon: const Icon(Icons.add, size: 17),
                            label: const Text('Create Room'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: adorPurple,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: List.generate(
                        3,
                        promoCard,
                      ),
                    ),
                    sectionTitle(
                      'My Room',
                      trailing: TextButton(
                        onPressed: createRoom,
                        child: const Text(
                          '+ Create',
                          style: TextStyle(
                            color: adorLightPurple,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: createRoom,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: adorSurface,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: adorPurple.withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: adorPurple,
                              child: Icon(
                                Icons.add,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Create Your Voice Room',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Start your own live conversation',
                                    style: TextStyle(
                                      color: adorMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: adorLightPurple,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                    sectionTitle('Following Friends'),
                    SizedBox(
                      height: 85,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          friendAvatar(
                            'https://i.pravatar.cc/150?img=11',
                            'Friend 1',
                          ),
                          friendAvatar(
                            'https://i.pravatar.cc/150?img=12',
                            'Friend 2',
                          ),
                          friendAvatar(
                            'https://i.pravatar.cc/150?img=13',
                            'Friend 3',
                          ),
                          friendAvatar(
                            'https://i.pravatar.cc/150?img=14',
                            'Friend 4',
                          ),
                          friendAvatar(
                            'https://i.pravatar.cc/150?img=15',
                            'Friend 5',
                          ),
                        ],
                      ),
                    ),
                    sectionTitle('Country & Region'),
                    SizedBox(
                      height: 37,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final selected = selectedCategory == index;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedCategory = index;
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? adorPurple
                                    : adorSurface,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                categories[index],
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    sectionTitle(
                      'Live Voice Rooms',
                      trailing: const Text(
                        'LIVE',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    liveRooms(),
                    sectionTitle('Discover Rooms'),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: sampleRooms.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.95,
                      ),
                      itemBuilder: (context, index) {
                        return roomCard(sampleRooms[index]);
                      },
                    ),
                  ],
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: adorSurface,
                border: Border(
                  top: BorderSide(
                    color: adorPurple.withValues(alpha: 0.25),
                  ),
                ),
              ),
              child: Row(
                children: [
                  buildBottomItem(Icons.home, 'Home', 0),
                  buildBottomItem(Icons.explore, 'Discover', 1),
                  buildBottomItem(Icons.message, 'Message', 2),
                  buildBottomItem(Icons.person, 'Profile', 3),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// ADOR LIVE VOICE ROOM
// ======================================================

class AdorRoomPage extends StatefulWidget {
  final String roomId;
  final String roomTitle;

  const AdorRoomPage({
    super.key,
    required this.roomId,
    required this.roomTitle,
  });

  @override
  State<AdorRoomPage> createState() => _AdorRoomPageState();
}

class _AdorRoomPageState extends State<AdorRoomPage> {
  final TextEditingController messageController =
      TextEditingController();

  int selectedRoomTab = 0;
  bool speakerOn = true;
  bool busy = false;

  final List<Map<String, dynamic>> gifts = [
    {'name': 'Rose', 'emoji': '🌹'},
    {'name': 'Heart', 'emoji': '❤️'},
    {'name': 'Flower', 'emoji': '🌸'},
    {'name': 'Star', 'emoji': '⭐'},
    {'name': 'Crown', 'emoji': '👑'},
    {'name': 'Diamond', 'emoji': '💎'},
  ];

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  void showNotice(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: adorPurple,
      ),
    );
  }

  Future<void> perform(Future<void> Function() action) async {
    if (busy) return;

    setState(() {
      busy = true;
    });

    try {
      await action();
    } catch (e) {
      showNotice('সমস্যা হয়েছে: $e');
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  Future<void> exitRoom(
    bool isHost,
  ) async {
    await perform(() async {
      if (isHost) {
        await RoomService.closeRoom(widget.roomId);
      } else {
        await RoomService.leaveRoom(widget.roomId);
      }

      if (!mounted) return;
      Navigator.pop(context);
    });
  }

  Future<void> sendText({
    String? text,
    String type = 'message',
  }) async {
    final value = (text ?? messageController.text).trim();

    if (value.isEmpty) return;

    await perform(() async {
      await RoomService.sendMessage(
        widget.roomId,
        value,
        type: type,
      );

      messageController.clear();
    });
  }

  Future<void> takeSeat(int seatNumber) async {
    await perform(() async {
      await RoomService.takeSeat(
        widget.roomId,
        seatNumber,
      );
    });
  }

  Future<void> releaseSeat(int seatNumber) async {
    await perform(() async {
      await RoomService.releaseSeat(
        widget.roomId,
        seatNumber,
      );
    });
  }

  Future<void> toggleMic(
    int seatNumber,
    bool currentValue,
  ) async {
    await perform(() async {
      await RoomService.setSeatMic(
        widget.roomId,
        seatNumber,
        !currentValue,
      );
    });
  }

  Future<void> showAnnouncementEditor(
    String currentAnnouncement,
  ) async {
    final controller = TextEditingController(
      text: currentAnnouncement,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: adorSurface,
          title: const Text(
            'Room Announcement',
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: controller,
            maxLength: 200,
            maxLines: 3,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Write announcement',
              hintStyle: TextStyle(color: adorMuted),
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
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result == null || !mounted) return;

    await perform(() async {
      await RoomService.updateAnnouncement(
        widget.roomId,
        result,
      );
    });
  }

  void openChatComposer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: adorSurface,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 15,
            right: 15,
            top: 18,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 15,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: messageController,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Write a message...',
                    hintStyle: const TextStyle(color: adorMuted),
                    filled: true,
                    fillColor: adorBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () async {
                  final value = messageController.text.trim();
                  if (value.isEmpty) return;

                  Navigator.pop(sheetContext);
                  await sendText(text: value);
                },
                icon: const Icon(
                  Icons.send,
                  color: adorLightPurple,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void openGiftPanel() {
    showModalBottomSheet(
      context: context,
      backgroundColor: adorSurface,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Choose a Gift',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 18),
                GridView.builder(
                  shrinkWrap: true,
                  itemCount: gifts.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1.25,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    final gift = gifts[index];

                    return InkWell(
                      onTap: () async {
                        Navigator.pop(sheetContext);

                        await sendText(
                          text:
                              '${gift['emoji']} ${gift['name']} Gift',
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: adorBackground,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              gift['emoji'] as String,
                              style: const TextStyle(fontSize: 27),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              gift['name'] as String,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                const Text(
                  'এটি আপাতত চ্যাটে Gift message পাঠাবে। Coin কাটবে না।',
                  style: TextStyle(
                    color: adorMuted,
                    fontSize: 10,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void openGamePanel() {
    showModalBottomSheet(
      context: context,
      backgroundColor: adorSurface,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Room Games',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 18),
                ListTile(
                  leading: const Icon(
                    Icons.casino,
                    color: adorLightPurple,
                  ),
                  title: const Text(
                    'Lucky Number',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    showNotice(
                      'Lucky Number গেমটি পরবর্তী ধাপে তৈরি হবে।',
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.quiz,
                    color: adorLightPurple,
                  ),
                  title: const Text(
                    'Quiz Game',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    showNotice(
                      'Quiz Game পরবর্তী ধাপে তৈরি হবে।',
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void openMorePanel(
    bool isHost,
    String announcement,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: adorSurface,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Room Options',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (isHost)
                ListTile(
                  leading: const Icon(
                    Icons.campaign,
                    color: adorLightPurple,
                  ),
                  title: const Text(
                    'Edit Announcement',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    showAnnouncementEditor(announcement);
                  },
                ),
              ListTile(
                leading: const Icon(
                  Icons.people,
                  color: adorLightPurple,
                ),
                title: const Text(
                  'Room Members',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showNotice(
                    'Room member list উপরের seat board-এ দেখা যাবে।',
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.info_outline,
                  color: adorLightPurple,
                ),
                title: const Text(
                  'Room Information',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showNotice('Room ID: ${widget.roomId}');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget roomHeader(
    Map<String, dynamic> room,
    bool isHost,
  ) {
    final hostName = room['hostName']?.toString() ?? 'Room Host';
    final hostId = room['hostId']?.toString() ?? '';
    final hostPhoto = room['hostPhotoUrl']?.toString() ?? '';

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      color: adorBackground,
      child: Row(
        children: [
          CircleAvatar(
            radius: 23,
            backgroundColor: adorPurple,
            backgroundImage: hostPhoto.isNotEmpty
                ? NetworkImage(hostPhoto)
                : null,
            child: hostPhoto.isEmpty
                ? const Icon(
                    Icons.person,
                    color: Colors.white,
                  )
                : null,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hostName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'ID: ${hostId.length > 10 ? hostId.substring(0, 10) : hostId}',
                  style: const TextStyle(
                    color: adorMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Announcement',
            onPressed: isHost
                ? () => showAnnouncementEditor(
                      room['announcement']?.toString() ?? '',
                    )
                : () => showNotice(
                      room['announcement']?.toString().isNotEmpty == true
                          ? room['announcement'].toString()
                          : 'No announcement',
                    ),
            icon: const Icon(
              Icons.campaign_outlined,
              color: adorLightPurple,
              size: 25,
            ),
          ),
          IconButton(
            tooltip: isHost ? 'Close Room' : 'Exit Room',
            onPressed: busy ? null : () => exitRoom(isHost),
            icon: const Icon(
              Icons.power_settings_new,
              color: Colors.redAccent,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }

  Widget roomScoreBar(
    Map<String, dynamic> room,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: adorSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          const Row(
            children: [
              Icon(
                Icons.emoji_events,
                color: adorLightPurple,
                size: 19,
              ),
              SizedBox(width: 6),
              Text(
                'Room Level 1',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Icon(
                Icons.people,
                color: adorLightPurple,
                size: 18,
              ),
              const SizedBox(width: 5),
              Text(
                '${room['memberCount'] ?? 1} Members',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const Row(
            children: [
              Icon(
                Icons.star,
                color: adorLightPurple,
                size: 18,
              ),
              SizedBox(width: 5),
              Text(
                '0',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget announcementBar(String announcement) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: adorPurple.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: adorPurple.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.campaign,
            color: adorLightPurple,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              announcement.isEmpty
                  ? 'Welcome to Ador Live Room!'
                  : announcement,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget seatBoard(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> seats,
    bool isHost,
  ) {
    final seatMap = <int, Map<String, dynamic>>{};

    for (final seat in seats) {
      final data = seat.data();
      final number = data['seatNumber'];

      if (number is int) {
        seatMap[number] = data;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 30,
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          crossAxisSpacing: 7,
          mainAxisSpacing: 7,
          childAspectRatio: 0.78,
        ),
        itemBuilder: (context, index) {
          final seatNumber = index + 1;
          final seat = seatMap[seatNumber];

          final occupied = seat != null;
          final seatUserId = seat?['userId']?.toString() ?? '';
          final currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';
          final isMine = occupied && seatUserId == currentUid;
          final micOn = seat?['micOn'] == true;

          final userName =
              seat?['userName']?.toString() ?? 'User';

          final photoUrl =
              seat?['photoUrl']?.toString() ?? '';

          return GestureDetector(
            onTap: () {
              if (!occupied) {
                takeSeat(seatNumber);
              } else if (isMine || isHost) {
                releaseSeat(seatNumber);
              } else {
                showNotice('$userName-এর Seat');
              }
            },
            child: Container(
              decoration: BoxDecoration(
                color: occupied
                    ? const Color(0xFF39204F)
                    : const Color(0xFF21172D),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isMine
                      ? adorLightPurple
                      : occupied
                          ? adorPurple
                          : const Color(0xFF513C64),
                  width: isMine ? 2 : 1,
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 17,
                          backgroundColor: adorPurple,
                          backgroundImage:
                              photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                          child: photoUrl.isEmpty
                              ? Icon(
                                  occupied
                                      ? Icons.person
                                      : Icons.mic_none,
                                  color: Colors.white,
                                  size: 17,
                                )
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          occupied ? userName : '$seatNumber',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (occupied)
                    Positioned(
                      right: 2,
                      top: 2,
                      child: Icon(
                        micOn ? Icons.mic : Icons.mic_off,
                        color: micOn
                            ? adorLightPurple
                            : adorMuted,
                        size: 12,
                      ),
                    ),
                  if (isMine)
                    Positioned(
                      left: 2,
                      bottom: 2,
                      child: GestureDetector(
                        onTap: () {
                          toggleMic(seatNumber, micOn);
                        },
                        child: Icon(
                          micOn ? Icons.mic : Icons.mic_off,
                          color: adorLightPurple,
                          size: 15,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget roomChatTabs() {
    const tabs = [
      'All',
      'Message',
      'Gift',
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: adorSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: List.generate(
          tabs.length,
          (index) {
            final selected = selectedRoomTab == index;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    selectedRoomTab = index;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? adorPurple
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    tabs[index],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: selected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget chatMessages() {
    return StreamBuilder<
        QuerySnapshot<Map<String, dynamic>>>(
      stream: RoomService.watchMessages(widget.roomId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Message লোড করা যায়নি।',
              style: TextStyle(color: adorMuted),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: adorLightPurple,
            ),
          );
        }

        final messages = snapshot.data?.docs ?? [];

        final filtered = messages.where((doc) {
          final data = doc.data();
          final type = data['type']?.toString() ?? 'message';
          final text = data['text']?.toString() ?? '';

          if (selectedRoomTab == 1) {
            return type == 'message' &&
                !text.contains('Gift');
          }

          if (selectedRoomTab == 2) {
            return text.contains('Gift');
          }

          return true;
        }).toList();

        if (filtered.isEmpty) {
          return const Center(
            child: Text(
              'এখনো কোনো Message নেই।',
              style: TextStyle(
                color: adorMuted,
                fontSize: 11,
              ),
            ),
          );
        }

        return ListView.builder(
          reverse: true,
          padding: const EdgeInsets.all(10),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final data = filtered[filtered.length - 1 - index].data();

            final sender =
                data['senderName']?.toString() ?? 'User';

            final text =
                data['text']?.toString() ?? '';

            final type =
                data['type']?.toString() ?? 'message';

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: type == 'hi' ? '👋 ' : '',
                    ),
                    TextSpan(
                      text: '$sender: ',
                      style: const TextStyle(
                        color: adorLightPurple,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    TextSpan(
                      text: text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget bottomRoomControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
      decoration: BoxDecoration(
        color: adorSurface,
        border: Border(
          top: BorderSide(
            color: adorPurple.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          roomControl(
            Icons.waving_hand,
            'Hi',
            () => sendText(
              text: '👋 Hi Everyone!',
              type: 'hi',
            ),
          ),
          roomControl(
            Icons.chat_bubble_outline,
            'Chat',
            openChatComposer,
          ),
          roomControl(
            Icons.casino_outlined,
            'Game',
            openGamePanel,
          ),
          roomControl(
            Icons.card_giftcard,
            'Gift',
            openGiftPanel,
          ),
          roomControl(
            speakerOn
                ? Icons.volume_up
                : Icons.volume_off,
            'Speaker',
            () {
              setState(() {
                speakerOn = !speakerOn;
              });
              showNotice(
                speakerOn
                    ? 'Speaker UI On'
                    : 'Speaker UI Off',
              );
            },
          ),
          roomControl(
            Icons.more_horiz,
            'More',
            () async {
              final room = await FirebaseFirestore.instance
                  .collection('rooms')
                  .doc(widget.roomId)
                  .get();

              if (!mounted) return;

              final data = room.data() ?? {};
              final isHost =
                  data['hostId'] ==
                  FirebaseAuth.instance.currentUser?.uid;

              openMorePanel(
                isHost,
                data['announcement']?.toString() ?? '',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget roomControl(
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: 3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: adorLightPurple,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: adorBackground,
      body: SafeArea(
        child: StreamBuilder<
            DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('rooms')
              .doc(widget.roomId)
              .snapshots(),
          builder: (context, roomSnapshot) {
            if (roomSnapshot.hasError) {
              return Center(
                child: Text(
                  'Room লোড করা যায়নি: ${roomSnapshot.error}',
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              );
            }

            if (!roomSnapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  color: adorLightPurple,
                ),
              );
            }

            final roomDoc = roomSnapshot.data!;

            if (!roomDoc.exists) {
              return const Center(
                child: Text(
                  'এই Room আর নেই।',
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            final room = roomDoc.data() ?? {};

            final isHost =
                room['hostId'] ==
                FirebaseAuth.instance.currentUser?.uid;

            final isLive = room['isLive'] == true;

            if (!isLive) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.meeting_room_outlined,
                      color: adorLightPurple,
                      size: 60,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'এই Room বন্ধ করা হয়েছে।',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('Back Home'),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                roomHeader(room, isHost),
                roomScoreBar(room),
                announcementBar(
                  room['announcement']?.toString() ?? '',
                ),
                Expanded(
                  flex: 6,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(12, 10, 12, 8),
                          child: Row(
                            children: [
                              Text(
                                'MIC SEATS',
                                style: TextStyle(
                                  color: adorLightPurple,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              Spacer(),
                              Text(
                                '30 Seats',
                                style: TextStyle(
                                  color: adorMuted,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StreamBuilder<
                            QuerySnapshot<Map<String, dynamic>>>(
                          stream: RoomService.watchSeats(
                            widget.roomId,
                          ),
                          builder: (context, seatSnapshot) {
                            if (seatSnapshot.hasError) {
                              return const Padding(
                                padding: EdgeInsets.all(15),
                                child: Text(
                                  'Seat লোড করা যায়নি।',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                  ),
                                ),
                              );
                            }

                            final seats =
                                seatSnapshot.data?.docs ?? [];

                            return seatBoard(
                              seats,
                              isHost,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                roomChatTabs(),
                Expanded(
                  flex: 3,
                  child: chatMessages(),
                ),
                bottomRoomControls(),
              ],
            );
          },
        ),
      ),
    );
  }
}
