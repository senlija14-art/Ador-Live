
import 'package:flutter/material.dart';

import '../models/room_model.dart';
import '../services/firebase_service.dart';
import '../services/zego_service.dart';

class LiveRoomScreen extends StatefulWidget {
  final RoomModel room;
  final bool isHost;

  const LiveRoomScreen({
    super.key,
    required this.room,
    required this.isHost,
  });

  @override
  State<LiveRoomScreen> createState() => _LiveRoomScreenState();
}

class _LiveRoomScreenState extends State<LiveRoomScreen> {
  final TextEditingController _messageController =
      TextEditingController();

  late final String _userId;
  late final String _userName;

  bool _leaving = false;

  @override
  void initState() {
    super.initState();

    _userId = widget.isHost
        ? widget.room.hostId
        : 'guest_${DateTime.now().microsecondsSinceEpoch}';

    _userName = widget.isHost
        ? widget.room.hostName
        : 'Ador Guest';

    if (!widget.isHost) {
      FirebaseService.instance.joinRoom(widget.room.id).catchError((error) {
        debugPrint('Join room error: $error');
      });
    }
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();

    if (message.isEmpty) return;

    _messageController.clear();

    try {
      await FirebaseService.instance.sendMessage(
        roomId: widget.room.id,
        userId: _userId,
        userName: _userName,
        message: message,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Message failed: $error')),
      );
    }
  }

  Future<void> _leaveRoom() async {
    if (_leaving) return;

    setState(() => _leaving = true);

    try {
      if (widget.isHost) {
        await FirebaseService.instance.closeRoom(widget.room.id);
      } else {
        await FirebaseService.instance.leaveRoom(widget.room.id);
      }
    } catch (error) {
      debugPrint('Leave room error: $error');
    }

    if (!mounted) return;

    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _messageController.dispose();

    if (widget.isHost) {
      FirebaseService.instance.closeRoom(widget.room.id).catchError((error) {
        debugPrint('Close room error: $error');
      });
    } else {
      FirebaseService.instance.leaveRoom(widget.room.id).catchError((error) {
        debugPrint('Leave room error: $error');
      });
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF160D2B),
      body: Stack(
        children: [
          Positioned.fill(
            child: ZegoService.buildRoom(
              roomID: widget.room.id,
              userID: _userId,
              userName: _userName,
              isHost: widget.isHost,
            ),
          ),

          // Room information
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xDD35145F),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.graphic_eq,
                      color: Color(0xFFFFC857),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.room.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            'Host: ${widget.room.hostName}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.people,
                      color: Color(0xFFFFC857),
                      size: 18,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${widget.room.memberCount}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Room chat
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: SafeArea(
              child: Container(
                height: 220,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xDD160D2B),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFFFC857).withOpacity(0.5),
                  ),
                ),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.chat,
                          color: Color(0xFFFFC857),
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Room Chat',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Expanded(
                      child: StreamBuilder(
                        stream: FirebaseService.instance
                            .messagesStream(widget.room.id),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return const Center(
                              child: Text(
                                'Chat unavailable',
                                style: TextStyle(color: Colors.white70),
                              ),
                            );
                          }

                          if (!snapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          final messages = snapshot.data!.docs;

                          if (messages.isEmpty) {
                            return const Center(
                              child: Text(
                                'No messages yet. Say hello!',
                                style: TextStyle(color: Colors.white70),
                              ),
                            );
                          }

                          return ListView.builder(
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              final data = messages[index].data();

                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                ),
                                child: RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${data['userName'] ?? 'User'}: ',
                                        style: const TextStyle(
                                          color: Color(0xFFFFC857),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      TextSpan(
                                        text: data['message'] ?? '',
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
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
                              hintText: 'Write a message...',
                              hintStyle: const TextStyle(
                                color: Colors.white54,
                              ),
                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              filled: true,
                              fillColor: Colors.white12,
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
            ),
          ),

          // Leave room button
          Positioned(
            right: 18,
            top: 85,
            child: ElevatedButton.icon(
              onPressed: _leaving ? null : _leaveRoom,
              icon: const Icon(Icons.call_end),
              label: const Text('Leave'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
