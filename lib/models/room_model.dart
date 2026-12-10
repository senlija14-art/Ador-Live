
class RoomModel {
  final String id;
  final String title;
  final String hostId;
  final String hostName;
  final String country;
  final String category;
  final int memberCount;
  final bool isLive;

  const RoomModel({
    required this.id,
    required this.title,
    required this.hostId,
    required this.hostName,
    this.country = 'Bangladesh',
    this.category = 'General',
    this.memberCount = 0,
    this.isLive = true,
  });

  factory RoomModel.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    return RoomModel(
      id: id,
      title: data['title'] ?? '',
      hostId: data['hostId'] ?? '',
      hostName: data['hostName'] ?? '',
      country: data['country'] ?? 'Bangladesh',
      category: data['category'] ?? 'General',
      memberCount: (data['memberCount'] as num?)?.toInt() ?? 0,
      isLive: data['isLive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'hostId': hostId,
      'hostName': hostName,
      'country': country,
      'category': category,
      'memberCount': memberCount,
      'isLive': isLive,
    };
  }
}
