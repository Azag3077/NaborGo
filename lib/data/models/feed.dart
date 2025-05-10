import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../enums.dart';

class PostDetails {
  const PostDetails({
    required this.id,
    required this.userId,
    this.postId,
    required this.title,
    this.content,
    required this.customerName,
    this.customerPhotoFileUri,
    this.distanceAwayInMetres,
    required this.createdOn,
    required this.fileUris,
    required this.hasSubmittedOffer,
    required this.status,
  });

  final int id;
  final String userId;
  final int? postId;
  final String title;
  final String? content;
  final String customerName;
  final String? customerPhotoFileUri;
  final num? distanceAwayInMetres;
  final DateTime createdOn;
  final List<String> fileUris;
  final bool hasSubmittedOffer;
  final FeedResponseStatus status;

  factory PostDetails.fromJson(Map<String, dynamic> json) {
    final hasSubmittedOffer = json['hasSubmittedOffer'];
    final status = hasSubmittedOffer
        ? FeedResponseStatus.$Pending
        : FeedResponseStatus.$Available;
    return PostDetails(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      content: json['content'],
      customerName: json['customerName'],
      customerPhotoFileUri: json['customerPhotoFileUri'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      hasSubmittedOffer: hasSubmittedOffer,
      status: status,
      createdOn: DateTime.parse('${json['createdOn']}Z').toUtc(),
      fileUris: (json['fileUris'] as List).cast<String>(),
    );
  }

  // Used in the screen where the post is accepted by the user.
  factory PostDetails.mapForAcceptedPostScreen(Map<String, dynamic> json) {
    return PostDetails(
      id: int.tryParse(json['PostId'].toString()) ?? 0,
      userId: '',
      title: json['Title'],
      content: json['Content'],
      customerName: json['CustomerName'],
      customerPhotoFileUri: json['CustomerPhotoFileUri'],
      distanceAwayInMetres:
          num.tryParse(json['DistanceAwayInMetres']?.toString() ?? ''),
      hasSubmittedOffer: true,
      status: FeedResponseStatus.$Accepted,
      createdOn: DateFormat('M/d/yyyy h:mm:ss a').parseUtc(json['CreatedOn']),
      fileUris: (json['fileUris'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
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
    required this.postId,
    required this.name,
    required this.photoFileUri,
    required this.response,
    required this.posterName,
    required this.posterPhotoFileUri,
    required this.postTitle,
    this.postContent,
    required this.createdOn,
    required this.postCreatedOn,
    required this.status,
    required this.price,
  });

  final int id;
  final int postId;
  final String name;
  final String photoFileUri;
  final String? response;
  final String posterName;
  final String posterPhotoFileUri;
  final String postTitle;
  final String? postContent;
  final DateTime createdOn;
  final DateTime postCreatedOn;
  final num price;
  final FeedResponseStatus status;

  factory FeedResponse.fromJson(Map<String, dynamic> json) {
    return FeedResponse(
      id: json['id'],
      postId: json['postId'],
      name: json['name'],
      photoFileUri: json['photoFileUri'],
      response: json['response'],
      posterName: json['posterName'],
      posterPhotoFileUri: json['posterPhotoFileUri'],
      postTitle: json['postTitle'],
      postContent: json['postContent'],
      price: json['price'],
      createdOn: DateTime.parse('${json['createdOn']}Z').toUtc(),
      postCreatedOn: DateTime.parse('${json['postCreatedOn']}Z').toUtc(),
      status: FeedResponseStatus.parse(json['state']),
    );
  }

  PostDetails toTaskDetails() {
    return PostDetails(
      id: id,
      postId: postId,
      userId: 'userId',
      title: postTitle,
      content: postContent,
      customerName: posterName,
      createdOn: createdOn,
      fileUris: [posterPhotoFileUri],
      hasSubmittedOffer: true,
      customerPhotoFileUri: posterPhotoFileUri,
      status: status,
    );
  }
}

enum FeedResponseStatus {
  $Available,
  $Pending,
  $Accepted,
  $AwaitingPayment,
  $Completed,
  $Lost;

  bool get isAvailable => this == $Available;

  bool get isPending => this == $Pending;

  bool get isAccepted => this == $Accepted;

  bool get isCompleted => this == $Completed;

  bool get isLost => this == $Lost;

  String get label => name.replaceAll(r'$', '');

  static FeedResponseStatus parse(String str) {
    return FeedResponseStatus.values.singleWhere((e) => e.label == str);
  }

  Color get fgColor {
    switch (this) {
      case FeedResponseStatus.$Available:
        return const Color(0xFFE0F7FA);
      case FeedResponseStatus.$Pending:
        return Colors.grey.shade700;
      case FeedResponseStatus.$Accepted:
        return Colors.white;
      case FeedResponseStatus.$AwaitingPayment:
        return const Color(0xFFFFF3E0);
      case FeedResponseStatus.$Completed:
        return const Color(0xFFE3F2FD);
      case FeedResponseStatus.$Lost:
        return const Color(0xFFFFEBEE);
    }
  }

  Color get bgColor {
    switch (this) {
      case FeedResponseStatus.$Available:
        return const Color(0xFF006064);
      case FeedResponseStatus.$Pending:
        return const Color(0xFFDADBE0);
      case FeedResponseStatus.$Accepted:
        return const Color(0xFF2E7D32);
      case FeedResponseStatus.$AwaitingPayment:
        return const Color(0xFFEF6C00);
      case FeedResponseStatus.$Completed:
        return const Color(0xFF1565C0);
      case FeedResponseStatus.$Lost:
        return const Color(0xFFB71C1C);
    }
  }
}

// Color get _getBgColor {
//   switch (feed.status) {
//     case FeedResponseStatus.$Pending:
//       return const Color(0xFFDADBE0);
//     case FeedResponseStatus.$Accepted:
//       return const Color(0xFF53B072);
//     case FeedResponseStatus.$Completed:
//       return const Color(0xFF53B072);
//     case FeedResponseStatus.$Lost:
//       return const Color(0xFFEC4755);
//   }
// }
//
// Color get _getFgColor {
//   switch (feed.status) {
//     case FeedResponseStatus.$Pending:
//       return Colors.white;
//     case FeedResponseStatus.$Accepted:
//       return Colors.white;
//     case FeedResponseStatus.$Completed:
//       return Colors.white;
//     case FeedResponseStatus.$Lost:
//       return Colors.white;
//   }
// }
