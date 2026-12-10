

import 'package:flutter/material.dart';

class LiveRoomScreen extends StatefulWidget {
  final String roomName;
  final String hostName;

  const LiveRoomScreen({
    super.key,
    required this.roomName,
    required this.hostName,
  });

  @override
  State<LiveRoomScreen> createState() => _LiveRoomScreenState();
}

class _LiveRoomScreenState extends State<LiveRoomScreen> {
  final TextEditingController _messageController =
      TextEditingController();

  final List<String> _messages = [
    'রুমে সবাইকে স্বাগতম!',
    'আসসালামু আলাইকুম ❤️',
    'কেমন আছেন সবাই?',
  ];

  bool _micOn = false;
  bool _soundOn = true;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final message = _messageController.text.trim();

    if (message.isEmpty) return;

    setState(() {
      _messages.add('You: $message');
      _messageController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF211238),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildRoomInfo(),
            _buildHost(),
            _buildMembers(),
            const Divider(color: Colors.white24),
            _buildChat(),
            _buildControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back,
              color: Colors.white,
            ),
          ),
          Expanded(
            child: Text(
              widget.roomName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.people, color: Colors.white),
          const SizedBox(width: 6),
          const Text(
            '12',
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.more_horiz, color: Colors.white),
        ],
      ),
    );
  }

  Widget _buildRoomInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF7137C8),
            Color(0xFF39205F),
          ],
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.graphic_eq,
            color: Color(0xFFFFC857),
            size: 30,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'ADOR LIVE AUDIO ROOM',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Icon(
            Icons.circle,
            color: Colors.greenAccent,
            size: 10,
          ),
          const SizedBox(width: 5),
          const Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHost() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFFFC857),
                width: 3,
              ),
            ),
            child: const CircleAvatar(
              radius: 42,
              backgroundColor: Color(0xFF7137C8),
              child: Icon(
                Icons.person,
                color: Colors.white,
                size: 48,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.hostName,
            style: const TextStyle(
              color: Color(0xFFFFC857),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'ROOM HOST',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembers() {
    final members = [
      'Rahim',
      'Karim',
      'Sadia',
      'Nadia',
      'Rafi',
      'Mim',
      'Sakib',
      'Tania',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 18,
        runSpacing: 18,
        children: members.map((name) {
          return SizedBox(
            width: 65,
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 25,
                  backgroundColor: Color(0xFF56347D),
                  child: Icon(
                    Icons.person,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChat() {
    return Expanded(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF302044),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Room Chat',
              style: TextStyle(
                color: Color(0xFFFFC857),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text(
                      _messages[index],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'মেসেজ লিখুন...',
                      hintStyle: const TextStyle(
                        color: Colors.white54,
                      ),
                      filled: true,
                      fillColor: const Color(0xFF211238),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(
                    Icons.send,
                    color: Color(0xFFFFC857),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
      color: const Color(0xFF180D25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _controlButton(
            icon: _micOn ? Icons.mic : Icons.mic_off,
            label: 'Mic',
            color: _micOn ? Colors.green : Colors.white,
            onTap: () {
              setState(() {
                _micOn = !_micOn;
              });
            },
          ),
          _controlButton(
            icon: _soundOn ? Icons.volume_up : Icons.volume_off,
            label: 'Sound',
            color: Colors.white,
            onTap: () {
              setState(() {
                _soundOn = !_soundOn;
              });
            },
          ),
          _controlButton(
            icon: Icons.card_giftcard,
            label: 'Gift',
            color: const Color(0xFFFFC857),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Gift feature will be added later.'),
                ),
              );
            },
          ),
          _controlButton(
            icon: Icons.person_add,
            label: 'Invite',
            color: Colors.white,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Invite feature will be added later.'),
                ),
              );
            },
          ),
          _controlButton(
            icon: Icons.call_end,
            label: 'Leave',
            color: Colors.redAccent,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
