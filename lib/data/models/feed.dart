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
      fileUris: fileUris,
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
    required this.fileUris,
  });

  final int id;
  final String title;
  final String? content;
  final String? state;
  final DateTime createdOn;
  final int offersCount;
  final List<String> fileUris;

  factory UserFeed.fromJson(Map<String, dynamic> json) {
    return UserFeed(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      state: json['state'],
      createdOn: DateTime.parse(json['createdOn']),
      offersCount: json['offersCount'],
      // TODO: Request that 'fileUris' is returned.
      fileUris: (json['fileUris'] as List?)?.cast<String>() ?? [],
    );
  }
}

enum ResponseStatus {
  pending('In-progress'),
  canceled(''),
  ;

  final String value;
  const ResponseStatus(this.value);
}

// "id": 0,
// "title": "string",
// "content": "string",
// "state": "string",
// "createdOn": "2025-04-11T19:44:14.159Z",
// "offersCount": 0
class UserResponse {
  const UserResponse({
    required this.id,
    required this.title,
    this.content,
    required this.state,
    required this.createdOn,
    required this.offersCount,
    required this.fileUris,
  });

  final int id;
  final String title;
  final String? content;
  final String? state;
  final DateTime createdOn;
  final int offersCount;
  final List<String> fileUris;

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    return UserResponse(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      state: json['state'],
      createdOn: DateTime.parse(json['createdOn']),
      offersCount: json['offersCount'],
      // TODO: Request that 'fileUris' is returned.
      fileUris: (json['fileUris'] as List?)?.cast<String>() ?? [],
    );
  }
}
