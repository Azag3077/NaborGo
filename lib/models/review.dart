class Review {
  Review({
    required this.id,
    required this.userId,
    required this.fullname,
    this.profilePic,
    required this.comment,
    required this.rating,
  });
  final String id;
  final String userId;
  final String fullname;
  final String? profilePic;
  final String comment;
  final int rating;
}
