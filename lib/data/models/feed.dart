import '../enums.dart';

class TaskDetails {
  const TaskDetails({
    required this.id,
    required this.userId,
    required this.title,
    this.content,
    required this.customerName,
    this.customerPhotoFileUri,
    this.distanceAwayInMetres,
    required this.createdOn,
    required this.fileUris,
    this.price,
    this.address,
  });

  final int id;
  final String userId;
  final String title;
  final String? content;
  final String customerName;
  final String? customerPhotoFileUri;
  final num? distanceAwayInMetres;
  final DateTime createdOn;
  final List<String> fileUris;
  final num? price;
  final String? address;

  factory TaskDetails.fromJson(Map<String, dynamic> json) {
    return TaskDetails(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      content: json['content'],
      customerName: json['customerName'],
      customerPhotoFileUri: json['customerPhotoFileUri'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      price: json['price'],
      address: json['address'],
      createdOn: DateTime.parse('${json['createdOn']}Z').toUtc(),
      fileUris: (json['fileUris'] as List).cast<String>(),
    );
  }

  UserFeed toUserFeed() {
    return UserFeed(
      id: id,
      title: title,
      content: content,
      status: FeedStatus.parse('Pending'),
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
    required this.status,
    required this.createdOn,
    required this.offersCount,
    required this.fileUris,
  });

  final int id;
  final String title;
  final String? content;
  final FeedStatus status;
  final DateTime createdOn;
  final int offersCount;
  final List<String> fileUris;

  factory UserFeed.fromJson(Map<String, dynamic> json) {
    return UserFeed(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      status: FeedStatus.parse(json['state']),
      createdOn: DateTime.parse('${json['createdOn']}Z').toUtc(),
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

class UserResponse {
  const UserResponse({
    required this.id,
    required this.name,
    required this.photoFileUri,
    required this.response,
    required this.posterName,
    required this.posterPhotoFileUri,
    required this.postTitle,
    required this.postContent,
    required this.createdOn,
  });

  final int id;
  final String name;
  final String? photoFileUri;
  final String? response;
  final String posterName;
  final String posterPhotoFileUri;
  final String postTitle;
  final String? postContent;
  final DateTime createdOn;

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    return UserResponse(
      id: json['id'],
      name: json['name'],
      photoFileUri: json['photoFileUri'],
      response: json['response'],
      posterName: json['posterName'],
      posterPhotoFileUri: json['posterPhotoFileUri'],
      postTitle: json['postTitle'],
      postContent: json['postContent'],
      createdOn: DateTime.parse('${json['createdOn']}Z').toUtc(),
    );
  }
}

class UserFeedResponse {
  const UserFeedResponse({
    required this.id,
    required this.response,
    required this.price,
    required this.userId,
    required this.name,
    required this.photoFileUri,
    required this.createdOn,
  });

  final int id;
  final String response;
  final num price;
  final String? userId;
  final String name;
  final String photoFileUri;
  final DateTime createdOn;

  factory UserFeedResponse.fromJson(Map<String, dynamic> json) {
    return UserFeedResponse(
      id: json['id'],
      response: json['response'],
      price: json['price'],
      userId: json['userId'],
      name: json['name'],
      photoFileUri: json['photoFileUri'],
      createdOn: DateTime.parse('${json['createdOn']}Z').toUtc(),
    );
  }
}

class FeedResponse {
  const FeedResponse({
    required this.id,
    required this.name,
    required this.photoFileUri,
    required this.response,
    required this.posterName,
    required this.posterPhotoFileUri,
    required this.postTitle,
    required this.postContent,
    required this.createdOn,
  });

  final int id;
  final String name;
  final String photoFileUri;
  final String? response;
  final String posterName;
  final String posterPhotoFileUri;
  final String postTitle;
  final String postContent;
  final DateTime createdOn;

  factory FeedResponse.fromJson(Map<String, dynamic> json) {
    return FeedResponse(
      id: json['id'],
      name: json['name'],
      photoFileUri: json['photoFileUri'],
      response: json['response'],
      posterName: json['posterName'],
      posterPhotoFileUri: json['posterPhotoFileUri'],
      postTitle: json['postTitle'],
      postContent: json['postContent'],
      createdOn: DateTime.parse('${json['createdOn']}Z').toUtc(),
    );
  }
}
