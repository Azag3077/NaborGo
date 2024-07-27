import 'review.dart';

class Service {
  Service({
    required this.id,
    required this.userId,
    required this.imageUrl,
    required this.title,
    required this.about,
    required this.price,
    required this.averageRating,
    required this.reviewCount,
    required this.reviews,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String imageUrl;
  final String title;
  final String about;
  final num price;
  final double averageRating;
  final double reviewCount;
  final List<Review> reviews;
  final DateTime createdAt;
  final DateTime updatedAt;
}
