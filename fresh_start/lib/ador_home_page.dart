
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'room_service.dart';

const Color purple = Color(0xFF7900E8);
const Color deepPurple = Color(0xFF31006D);
const Color lightPurple = Color(0xFFEEDBFF);

class AdorHomePage extends StatefulWidget {
  const AdorHomePage({super.key});

  @override
  State<AdorHomePage> createState() => _AdorHomePageState();
}

class _AdorHomePageState extends State<AdorHomePage> {
  int selectedTop = 1;
  int selectedCategory = 0;
  int selectedBottom = 0;

  final List<String> topTabs = ['Following', 'Party', 'Live'];

  final List<String> categories = [
    'All',
    'Bangladesh',
    'South Asia',
    'Southeast Asia',
    'Latin',
    'Others',
  ];

  final List<String> promoTitles = [
    'VIP Privilege',
    'Daily Rewards',
    'Rank Challenge',
  ];

  final List<IconData> promoIcons = [
    Icons.workspace_premium,
    Icons.card_giftcard,
    Icons.emoji_events,
  ];

  final List<String> promoImages = [
    'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=700',
    'https://images.unsplash.com/photo-1513151233558-d860c5398176?w=700',
    'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=700',
  ];

  final List<String> roomImages = [
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=700',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=700',
    'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=700',
    'https://images.unsplash.com/photo-1531123897727-8f129e1688ce?w=700',
  ];

  final List<String> friends = [
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200',
    'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=200',
    'https://images.unsplash.com/photo-1531123897727-8f129e1688ce?w=200',
  ];

  Future<void> createRoom() async {
    final controller = TextEditingController();

    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Voice Room'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter room name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (title == null || title.isEmpty || !mounted) return;

    try {
      final roomId = await RoomService.createRoom(title);
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdorRoomPage(
            roomId: roomId,
            roomTitle: title,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Room তৈরি করা যায়নি: $e')),
      );
    }
  }

  Future<void> openRoom(String id, String title) async {
    try {
      await RoomService.joinRoom(id);
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdorRoomPage(
            roomId: id,
            roomTitle: title,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Room-এ প্রবেশ করা যায়নি: $e')),
      );
    }
  }

  Widget networkImage(
    String url, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        color: deepPurple,
        child: const Icon(
          Icons.person,
          color: Colors.white,
          size: 35,
        ),
      ),
    );
  }

  Widget promoCard(int index) {
    return Expanded(
      child: Container(
        height: 112,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFFB700FF), Color(0xFF43008C)],
          ),
          boxShadow: [
            BoxShadow(
              color: purple.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: 5,
              top: 8,
              child: Icon(
                promoIcons[index],
                color: Colors.white.withValues(alpha: 0.9),
                size: 62,
              ),
            ),
            Positioned(
              left: 10,
              bottom: 12,
              right: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    promoTitles[index],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Text(
                      'Join Now ›',
                      style: TextStyle(
                        color: deepPurple,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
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

  Widget friendAvatar(String url, {double size = 58}) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: purple, width: 2),
      ),
      child: ClipOval(
        child: networkImage(url, width: size, height: size),
      ),
    );
  }

  Widget roomCard(
    String id,
    Map<String, dynamic> data,
    int index,
  ) {
    final title = data['title']?.toString() ?? 'Voice Room';
    final host = data['hostName']?.toString() ?? 'Ador Host';
    final count = data['memberCount'] ?? 0;

    return GestureDetector(
      onTap: () => openRoom(id, title),
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          boxShadow: [
            BoxShadow(
              color: purple.withValues(alpha: 0.12),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(19),
                    ),
                    child: SizedBox.expand(
                      child: networkImage(
                        roomImages[index % roomImages.length],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 9,
                    left: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: purple,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.play_arrow,
                              color: Colors.white, size: 15),
                          Text(
                            'LIVE',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 9,
                    top: 9,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            deepPurple.withValues(alpha: 0.95),
                          ],
                        ),
                      ),
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.workspace_premium,
                          color: purple, size: 17),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          host,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const Icon(Icons.people,
                          color: purple, size: 17),
                      const SizedBox(width: 3),
                      Text('$count'),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Container(
                    height: 32,
                    decoration: BoxDecoration(
                      color: purple,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Center(
                      child: Text(
                        'Join Room  ›',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(30),
            child: Center(
              child: CircularProgressIndicator(color: purple),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Center(child: Text('Room লোড করা যায়নি।'));
        }

        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(35),
            child: Center(
              child: Text(
                'এখনো কোনো Live Room নেই।\nCreate Room চাপ দিয়ে শুরু করুন।',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          itemCount: docs.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 5,
            crossAxisSpacing: 5,
            childAspectRatio: 0.73,
          ),
          itemBuilder: (context, index) {
            return roomCard(
              docs[index].id,
              docs[index].data(),
              index,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAFF),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF8E00FF), Color(0xFF350078)],
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.headphones,
                            color: Colors.white, size: 42),
                        const SizedBox(width: 9),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ador Live',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 27,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '● Online',
                                style: TextStyle(
                                  color: Color(0xFFD9B5FF),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.search,
                              color: Colors.white, size: 29),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.card_giftcard,
                              color: Colors.white, size: 27),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: List.generate(3, (i) {
                        return Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => selectedTop = i),
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 4),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 11),
                              decoration: BoxDecoration(
                                color: selectedTop == i
                                    ? const Color(0xFFB500FF)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(25),
                              ),
                              child: Text(
                                topTabs[i],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: selectedTop == i
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),

            // Promotional banner
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 15, 13, 13),
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB600FF), Color(0xFF31006D)],
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: networkImage(
                          'https://images.unsplash.com/photo-1513151233558-d860c5398176?w=1000',
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          color: deepPurple.withValues(alpha: 0.48),
                        ),
                      ),
                      const Positioned(
                        left: 18,
                        top: 22,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ador Live Party',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 23,
                              ),
                            ),
                            SizedBox(height: 7),
                            Text(
                              'Meet Friends • Share Happiness',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(height: 15),
                            Text(
                              'Join the Celebration  ›',
                              style: TextStyle(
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
            ),

            // Three promotional cards
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: List.generate(3, promoCard),
                ),
              ),
            ),

            // My Room
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15, 20, 15, 10),
                child: Row(
                  children: [
                    const Icon(Icons.home, color: purple, size: 24),
                    const SizedBox(width: 7),
                    const Expanded(
                      child: Text(
                        'My Room',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                          color: deepPurple,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: createRoom,
                      child: const Text('See All ›'),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: SizedBox(
                height: 105,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    GestureDetector(
                      onTap: createRoom,
                      child: Column(
                        children: [
                          Container(
                            width: 62,
                            height: 62,
                            decoration: const BoxDecoration(
                              color: purple,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add,
                                color: Colors.white, size: 36),
                          ),
                          const SizedBox(height: 5),
                          const Text('Create'),
                        ],
                      ),
                    ),
                    ...friends.map(
                      (url) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        child: Column(
                          children: [
                            friendAvatar(url),
                            const SizedBox(height: 5),
                            const Text('Hot'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Country categories
            SliverToBoxAdapter(
              child: SizedBox(
                height: 58,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () =>
                          setState(() => selectedCategory = index),
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 7),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15),
                        decoration: BoxDecoration(
                          color: selectedCategory == index
                              ? purple
                              : lightPurple,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Center(
                          child: Text(
                            categories[index],
                            style: TextStyle(
                              color: selectedCategory == index
                                  ? Colors.white
                                  : deepPurple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Live Rooms heading
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 5),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '🔥 Live Rooms',
                        style: TextStyle(
                          color: deepPurple,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('See All ›'),
                    ),
                  ],
                ),
              ),
            ),

            // Live room grid
            SliverToBoxAdapter(child: liveRooms()),

            // Announcement
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(13, 15, 13, 15),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: lightPurple,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.campaign,
                        color: purple, size: 38),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Room Announcement',
                            style: TextStyle(
                              color: deepPurple,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text('Welcome to Ador Live Family 💜'),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: deepPurple),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(top: 9, bottom: 8),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF7900E8), Color(0xFF350078)],
          ),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(23),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            bottomItem(Icons.home, 'Home', 0),
            bottomItem(Icons.explore, 'Discover', 1),
            bottomItem(Icons.chat_bubble, 'Message', 2),
            bottomItem(Icons.person, 'Profile', 3),
          ],
        ),
      ),
    );
  }

  Widget bottomItem(IconData icon, String label, int index) {
    final active = selectedBottom == index;
    return GestureDetector(
      onTap: () => setState(() => selectedBottom = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: active ? Colors.white : Colors.white70,
              size: 27,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : Colors.white70,
                fontSize: 12,
                fontWeight:
                    active ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Room screen
class AdorRoomPage extends StatelessWidget {
  final String roomId;
  final String roomTitle;

  const AdorRoomPage({
    super.key,
    required this.roomId,
    required this.roomTitle,
  });

  Future<void> leave(BuildContext context, bool isHost) async {
    try {
      if (isHost) {
        await RoomService.closeRoom(roomId);
      } else {
        await RoomService.leaveRoom(roomId);
      }
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFF210047),
      appBar: AppBar(
        backgroundColor: deepPurple,
        foregroundColor: Colors.white,
        title: Text(roomTitle),
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('rooms')
            .doc(roomId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (!snapshot.data!.exists) {
            return const Center(
              child: Text(
                'Room পাওয়া যায়নি',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final data = snapshot.data!.data()!;
          final hostId = data['hostId'];
          final isHost = uid == hostId;
          final members = List<String>.from(data['members'] ?? []);

          if (data['isLive'] != true) {
            return const Center(
              child: Text(
                'এই Room বন্ধ হয়ে গেছে',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return Column(
            children: [
              const SizedBox(height: 15),
              const Icon(
                Icons.headphones,
                color: Colors.white,
                size: 65,
              ),
              const SizedBox(height: 10),
              Text(
                roomTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'LIVE ROOM  •  ${members.length} Members',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 25),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: members.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 15,
                    crossAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    final memberId = members[index];
                    return Column(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: purple,
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          memberId == hostId ? 'Host' : 'Member',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  color: deepPurple,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(25),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    roomButton(Icons.waving_hand, 'Hi'),
                    roomButton(Icons.chat, 'Chat'),
                    roomButton(Icons.sports_esports, 'Game'),
                    roomButton(Icons.card_giftcard, 'Gift'),
                    roomButton(Icons.volume_up, 'Speaker'),
                    roomButton(Icons.more_horiz, 'More'),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purpleAccent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => leave(context, isHost),
                    child: Text(isHost ? 'Close Room' : 'Leave Room'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget roomButton(IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
      ],
    );
  }
}
