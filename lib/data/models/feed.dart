import 'package:intl/intl.dart';

import '../../utils/date_time_utils.dart';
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
    this.vendorPhoneNumber,
    this.customerPhoneNumber,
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
  final RegularOrderStatus status;
  final String? vendorPhoneNumber;
  final String? customerPhoneNumber;

  factory PostDetails.fromJson(Map<String, dynamic> json, [String? userId]) {
    // Defensive parsing: some fields may be missing or null from the API.
    final bool hasSubmittedOffer = json['hasSubmittedOffer'] ?? false;

    final status = RegularOrderStatus.values.singleWhere(
      (e) => e.label == json['state'],
      orElse: () => hasSubmittedOffer || userId == json['userId']
          ? RegularOrderStatus.$Pending
          : RegularOrderStatus.$Available,
    );

    // createdOn: try to parse safely; fall back to current time if missing or
    // unparseable to avoid throwing during JSON parsing.
    DateTime createdOn;
    try {
      final raw = json['createdOn']?.toString();
      if (raw == null || raw.isEmpty) {
        createdOn = DateTime.now().toUtc();
      } else {
        // Some backends provide an ISO string with/without timezone. Adding 'Z'
        // unconditionally can cause issues if the string already contains a
        // timezone, so try parsing directly first and then fallback.
        createdOn = DateTime.tryParse(raw) ?? DateTime.tryParse('${raw}Z') ?? DateTime.now().toUtc();
        createdOn = createdOn.toUtc();
      }
    } catch (_) {
      createdOn = DateTime.now().toUtc();
    }

    // fileUris: may be null or missing; default to empty list.
    final List<String> fileUris = (json['fileUris'] as List<dynamic>?)
            ?.map((e) => e?.toString() ?? '')
            .where((s) => s.isNotEmpty)
            .toList() ??
        <String>[];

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
      createdOn: createdOn,
      fileUris: fileUris,
      vendorPhoneNumber: json['vendorPhoneNumber'],
      customerPhoneNumber: json['customerPhoneNumber'],
    );
  }

  PostDetails copyWith({
    int? id,
    String? userId,
    int? postId,
    String? title,
    String? content,
    String? customerName,
    String? customerPhotoFileUri,
    num? distanceAwayInMetres,
    DateTime? createdOn,
    List<String>? fileUris,
    bool? hasSubmittedOffer,
    RegularOrderStatus? status,
    String? vendorPhoneNumber,
    String? customerPhoneNumber,
  }) {
    return PostDetails(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      postId: postId ?? this.postId,
      title: title ?? this.title,
      content: content ?? this.content,
      customerName: customerName ?? this.customerName,
      customerPhotoFileUri: customerPhotoFileUri ?? this.customerPhotoFileUri,
      distanceAwayInMetres: distanceAwayInMetres ?? this.distanceAwayInMetres,
      createdOn: createdOn ?? this.createdOn,
      fileUris: fileUris ?? this.fileUris,
      hasSubmittedOffer: hasSubmittedOffer ?? this.hasSubmittedOffer,
      status: status ?? this.status,
      vendorPhoneNumber: vendorPhoneNumber ?? this.vendorPhoneNumber,
      customerPhoneNumber: customerPhoneNumber ?? this.customerPhoneNumber,
    );
  }

  // Used in the screen where the post is accepted by the user.
  factory PostDetails.mapForAcceptedPostScreen(Map<String, dynamic> json) {
    return PostDetails(
      postId: int.tryParse(json['Id'].toString()) ?? 0,
      id: int.tryParse(json['Id'].toString()) ?? 0,
      //TODO
      userId: json['UserId'],
      title: json['Title'],
      content: json['Content'],
      customerName: json['CustomerName'],
      customerPhotoFileUri: json['CustomerPhotoFileUri'],
      distanceAwayInMetres:
          num.tryParse(json['DistanceAwayInMetres']?.toString() ?? ''),
      hasSubmittedOffer: false,
      status: RegularOrderStatus.$Pending,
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
      status: RegularOrderStatus.parse('Pending'),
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
  final RegularOrderStatus status;
  final DateTime createdOn;
  final int offersCount;
  final List<String> fileUris;

  factory UserFeed.fromJson(Map<String, dynamic> json) {
    return UserFeed(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      status: RegularOrderStatus.parse(json['state']),
      createdOn: parseUtcSafe(json['createdOn']),
      offersCount: json['offersCount'],
      fileUris: (json['fileUris'] as List?)?.cast<String>() ?? [],
    );
  }

  UserFeed copyWith({
    int? id,
    String? title,
    String? content,
    RegularOrderStatus? status,
    DateTime? createdOn,
    int? offersCount,
    List<String>? fileUris,
  }) {
    return UserFeed(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      status: status ?? this.status,
      createdOn: createdOn ?? this.createdOn,
      offersCount: offersCount ?? this.offersCount,
      fileUris: fileUris ?? this.fileUris,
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
  final RegularOrderStatus status;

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
      createdOn: parseUtcSafe(json['createdOn']),
      postCreatedOn: parseUtcSafe(json['postCreatedOn']),
      status: RegularOrderStatus.parse(json['state']),
    );
  }

  FeedResponse copyWith({
    int? id,
    int? postId,
    String? name,
    String? photoFileUri,
    String? response,
    String? posterName,
    String? posterPhotoFileUri,
    String? postTitle,
    String? postContent,
    DateTime? createdOn,
    DateTime? postCreatedOn,
    num? price,
    RegularOrderStatus? status,
  }) {
    return FeedResponse(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      name: name ?? this.name,
      photoFileUri: photoFileUri ?? this.photoFileUri,
      response: response ?? this.response,
      posterName: posterName ?? this.posterName,
      posterPhotoFileUri: posterPhotoFileUri ?? this.posterPhotoFileUri,
      postTitle: postTitle ?? this.postTitle,
      status: status ?? this.status,
      postContent: postContent ?? this.postContent,
      createdOn: createdOn ?? this.createdOn,
      postCreatedOn: postCreatedOn ?? this.postCreatedOn,
      price: price ?? this.price,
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
