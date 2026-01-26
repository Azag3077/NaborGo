class BlockedUser {
  final String id;
  final String username;
  final DateTime blockedAt;

  BlockedUser({
    required this.id,
    required this.username,
    required this.blockedAt,
  });

  factory BlockedUser.fromJson(Map<String, dynamic> json) {
    final String username = '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim();
    
    return BlockedUser(
      id: json['blockedUserId']?.toString() ?? '',
      username: username.isNotEmpty ? username : 'Unknown User',
      blockedAt: json['blockedOn'] != null
          ? DateTime.parse(json['blockedOn'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'blockedAt': blockedAt.toIso8601String(),
    };
  }
}
