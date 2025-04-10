class Feed {
  const Feed({
    required this.id,
    required this.userId,
    required this.title,
    this.content,
    required this.customerName,
    this.customerPhotoFileUri,
    this.distanceAwayInMetres,
    required this.createdOn,
    required this.fileUris,
  });

  final int id;
  final String userId;
  final String title;
  final String? content;
  final String customerName;
  final String? customerPhotoFileUri;
  final double? distanceAwayInMetres;
  final DateTime createdOn;
  final List<String> fileUris;

  factory Feed.fromJson(Map<String, dynamic> json) {
    return Feed(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      content: json['content'],
      customerName: json['customerName'],
      customerPhotoFileUri: json['customerPhotoFileUri'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      createdOn: DateTime.parse(json['createdOn']),
      fileUris: (json['fileUris'] as List).cast<String>(),
    );
  }

  UserFeed toUserFeed() {
    return UserFeed(
      id: id,
      title: title,
      state: 'state',
      createdOn: createdOn,
      offersCount: 0,
    );
  }
}

class UserFeed {
  const UserFeed({
    required this.id,
    required this.title,
    this.content,
    required this.state,
    required this.createdOn,
    required this.offersCount,
  });

  final int id;
  final String title;
  final String? content;
  final String? state;
  final DateTime createdOn;
  final int offersCount;

  factory UserFeed.fromJson(Map<String, dynamic> json) {
    return UserFeed(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      state: json['state'],
      createdOn: DateTime.parse(json['createdOn']),
      offersCount: json['offersCount'],
    );
  }
}
