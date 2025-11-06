import '../../utils/date_time_utils.dart';

class Reviews {
  const Reviews({
    this.totalCount = 0,
    this.reviews = const [],
  });

  final int totalCount;
  final List<Review> reviews;

  factory Reviews.fromJson(Map<String, dynamic> json) {
    return Reviews(
      totalCount: json['totalCount'],
      reviews:
          json['data'].map<Review>((json) => Review.fromJson(json)).toList(),
    );
  }
}

class Review {
  Review({
    required this.firstname,
    required this.lastname,
    this.profilePic,
    required this.comment,
    required this.rating,
    required this.createdOn
  });

  final String firstname;
  final String lastname;
  final String? profilePic;
  final String comment;
  final int rating;
  final DateTime createdOn;

  String get fullname => '$firstname $lastname';

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      firstname: json['firstName'],
      lastname: json['lastName'],
      comment: json['comment'],
      rating: json['rating'],
      createdOn: parseUtcSafe(json['createdOn']).toLocal()
    );
  }
}
