// enum FeedItemType {
//   feed,
//   post,
//   offer;
//
//   bool get isFeed => this == feed;
//
//   bool get isPersonalPost => this == post;
//
//   bool get isOffer => this == offer;
// }
//
// sealed class CommunityData {
//   const CommunityData();
//
//   FeedItemType get type;
//
//   Map<String, dynamic> toJson();
// }
//
// class Feed extends CommunityData {
//   const Feed({
//     required this.id,
//     required this.title,
//     this.content,
//     required this.userId,
//     required this.customerName,
//     required this.customerPhotoFileUri,
//     required this.distanceAwayInMetres,
//     required this.hasSubmittedOffer,
//     required this.createdOn,
//     required this.fileUris,
//   });
//
//   final int id;
//   final String title;
//   final String? content;
//   final String userId;
//   final String customerName;
//   final String customerPhotoFileUri;
//   final double distanceAwayInMetres;
//   final bool hasSubmittedOffer;
//   final DateTime createdOn;
//   final List<String> fileUris;
//
//   @override
//   FeedItemType get type => FeedItemType.feed;
//
//   factory Feed.fromJson(Map<String, dynamic> json) {
//     return Feed(
//       id: json['id'],
//       title: json['title'],
//       content: json['content'],
//       userId: json['userId'],
//       customerName: json['customerName'],
//       customerPhotoFileUri: json['customerPhotoFileUri'],
//       distanceAwayInMetres: (json['distanceAwayInMetres'] as num).toDouble(),
//       hasSubmittedOffer: json['hasSubmittedOffer'],
//       createdOn: DateTime.parse(json['createdOn']),
//       fileUris: List<String>.from(json['fileUris']),
//     );
//   }
//
//   @override
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'title': title,
//       'content': content,
//       'userId': userId,
//       'customerName': customerName,
//       'customerPhotoFileUri': customerPhotoFileUri,
//       'distanceAwayInMetres': distanceAwayInMetres,
//       'hasSubmittedOffer': hasSubmittedOffer,
//       'createdOn': createdOn.toIso8601String(),
//       'fileUris': fileUris,
//     };
//   }
// }
//
// class Post extends CommunityData {
//   const Post({
//     required this.id,
//     required this.title,
//     this.content,
//     required this.state,
//     required this.offersCount,
//     required this.createdOn,
//     required this.fileUris,
//   });
//
//   @override
//   FeedItemType get type => FeedItemType.feed;
//
//   final int id;
//   final String title;
//   final String? content;
//   final String state;
//   final int offersCount;
//   final DateTime createdOn;
//   final List<String> fileUris;
//
//   factory Post.fromJson(Map<String, dynamic> json) {
//     return Post(
//       id: json['id'],
//       title: json['title'],
//       content: json['content'],
//       state: json['state'],
//       offersCount: json['offersCount'],
//       createdOn: DateTime.parse(json['createdOn']),
//       fileUris: List<String>.from(json['fileUris']),
//     );
//   }
//
//   @override
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'title': title,
//       'content': content,
//       'state': state,
//       'offersCount': offersCount,
//       'createdOn': createdOn.toIso8601String(),
//       'fileUris': fileUris,
//     };
//   }
// }
//
// class Offer extends CommunityData {
//   const Offer({
//     required this.id,
//     required this.postId,
//     required this.name,
//     required this.photoFileUri,
//     this.response,
//     required this.posterName,
//     required this.posterPhotoFileUri,
//     required this.postTitle,
//     required this.state,
//     this.postContent,
//     required this.createdOn,
//     required this.postCreatedOn,
//     required this.price,
//   });
//
//   @override
//   FeedItemType get type => FeedItemType.feed;
//
//   final int id;
//   final int postId;
//   final String name;
//   final String photoFileUri;
//   final String? response;
//   final String posterName;
//   final String posterPhotoFileUri;
//   final String postTitle;
//   final String state;
//   final String? postContent;
//   final DateTime createdOn;
//   final DateTime postCreatedOn;
//   final double price;
//
//   factory Offer.fromJson(Map<String, dynamic> json) {
//     return Offer(
//       id: json['id'],
//       postId: json['postId'],
//       name: json['name'],
//       photoFileUri: json['photoFileUri'],
//       response: json['response'],
//       posterName: json['posterName'],
//       posterPhotoFileUri: json['posterPhotoFileUri'],
//       postTitle: json['postTitle'],
//       state: json['state'],
//       postContent: json['postContent'],
//       createdOn: DateTime.parse(json['createdOn']),
//       postCreatedOn: DateTime.parse(json['postCreatedOn']),
//       price: (json['price'] as num).toDouble(),
//     );
//   }
//
//   @override
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'postId': postId,
//       'name': name,
//       'photoFileUri': photoFileUri,
//       'response': response,
//       'posterName': posterName,
//       'posterPhotoFileUri': posterPhotoFileUri,
//       'postTitle': postTitle,
//       'state': state,
//       'postContent': postContent,
//       'createdOn': createdOn.toIso8601String(),
//       'postCreatedOn': postCreatedOn.toIso8601String(),
//       'price': price,
//     };
//   }
// }
//
// void aa(CommunityData a) {
//   a.type;
//   // final a = CommunityData();
// }
