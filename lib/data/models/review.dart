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
  });

  final String firstname;
  final String lastname;
  final String? profilePic;
  final String comment;
  final double rating;

  String get fullname => '$firstname $lastname';

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      firstname: json['reviewerFirstName'],
      lastname: json['reviewerLastName'],
      comment: json['comment'],
      rating: json['rating'],
    );
  }
}
