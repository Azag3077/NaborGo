// enum Type {}

sealed class PostData {
  const PostData();

  factory PostData.fromJson(Map<String, dynamic> json) {
    Type;
    if (json.containsKey('userId')) {
      return GeneralPost.fromJson(json);
    } else if (json.containsKey('offersCount')) {
      return DetailedPost.fromJson(json);
    } else if (json.containsKey('postId')) {
      return OfferPost.fromJson(json);
    } else {
      throw Exception('Unknown post type');
    }
  }

  Map<String, dynamic> toJson();
}

// ------------------- General Post -------------------
class GeneralPost extends PostData {
  const GeneralPost({
    required this.id,
    required this.title,
    this.content,
    required this.userId,
    required this.customerName,
    required this.customerPhotoFileUri,
    required this.distanceAwayInMetres,
    required this.hasSubmittedOffer,
    required this.createdOn,
    required this.fileUris,
  });

  final int id;
  final String title;
  final String? content;
  final String userId;
  final String customerName;
  final String customerPhotoFileUri;
  final double distanceAwayInMetres;
  final bool hasSubmittedOffer;
  final DateTime createdOn;
  final List<String> fileUris;

  factory GeneralPost.fromJson(Map<String, dynamic> json) {
    return GeneralPost(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      userId: json['userId'],
      customerName: json['customerName'],
      customerPhotoFileUri: json['customerPhotoFileUri'],
      distanceAwayInMetres: (json['distanceAwayInMetres'] as num).toDouble(),
      hasSubmittedOffer: json['hasSubmittedOffer'],
      createdOn: DateTime.parse(json['createdOn']),
      fileUris: List<String>.from(json['fileUris']),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'userId': userId,
      'customerName': customerName,
      'customerPhotoFileUri': customerPhotoFileUri,
      'distanceAwayInMetres': distanceAwayInMetres,
      'hasSubmittedOffer': hasSubmittedOffer,
      'createdOn': createdOn.toIso8601String(),
      'fileUris': fileUris,
    };
  }
}

// ------------------- Detailed Post -------------------
class DetailedPost extends PostData {
  const DetailedPost({
    required this.id,
    required this.title,
    this.content,
    required this.state,
    required this.offersCount,
    required this.createdOn,
    required this.fileUris,
  });

  final int id;
  final String title;
  final String? content;
  final String state;
  final int offersCount;
  final DateTime createdOn;
  final List<String> fileUris;

  factory DetailedPost.fromJson(Map<String, dynamic> json) {
    return DetailedPost(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      state: json['state'],
      offersCount: json['offersCount'],
      createdOn: DateTime.parse(json['createdOn']),
      fileUris: List<String>.from(json['fileUris']),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'state': state,
      'offersCount': offersCount,
      'createdOn': createdOn.toIso8601String(),
      'fileUris': fileUris,
    };
  }
}

// ------------------- Offer Post -------------------
class OfferPost extends PostData {
  const OfferPost({
    required this.id,
    required this.postId,
    required this.name,
    required this.photoFileUri,
    this.response,
    required this.posterName,
    required this.posterPhotoFileUri,
    required this.postTitle,
    required this.state,
    this.postContent,
    required this.createdOn,
    required this.postCreatedOn,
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
  final String state;
  final String? postContent;
  final DateTime createdOn;
  final DateTime postCreatedOn;
  final double price;

  factory OfferPost.fromJson(Map<String, dynamic> json) {
    return OfferPost(
      id: json['id'],
      postId: json['postId'],
      name: json['name'],
      photoFileUri: json['photoFileUri'],
      response: json['response'],
      posterName: json['posterName'],
      posterPhotoFileUri: json['posterPhotoFileUri'],
      postTitle: json['postTitle'],
      state: json['state'],
      postContent: json['postContent'],
      createdOn: DateTime.parse(json['createdOn']),
      postCreatedOn: DateTime.parse(json['postCreatedOn']),
      price: (json['price'] as num).toDouble(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'name': name,
      'photoFileUri': photoFileUri,
      'response': response,
      'posterName': posterName,
      'posterPhotoFileUri': posterPhotoFileUri,
      'postTitle': postTitle,
      'state': state,
      'postContent': postContent,
      'createdOn': createdOn.toIso8601String(),
      'postCreatedOn': postCreatedOn.toIso8601String(),
      'price': price,
    };
  }
}

// ------------------- Example Usage -------------------
// void main() {
//   const generalPostJson = '''{
//     "id": 50179,
//     "title": "I would want to explore",
//     "content": null,
//     "userId": "f74f36b7-fff1-478e-83ba-1f8e494aa9f1",
//     "customerName": "Az",
//     "customerPhotoFileUri": "https://example.com/image.jpg",
//     "distanceAwayInMetres": 2.7,
//     "hasSubmittedOffer": false,
//     "createdOn": "2025-08-02T23:40:49.2263203",
//     "fileUris": []
//   }''';
//
//   final postData = PostData.fromJson(jsonDecode(generalPostJson));
//   print(postData.runtimeType); // GeneralPost
// }
