class Appointment {
  Appointment({
    required this.id,
    required this.userId,
    required this.username,
    required this.phoneNumber,
    required this.profileImgUrl,
    required this.dateTime,
    required this.location,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String username;
  final String phoneNumber;
  final String profileImgUrl;
  final String dateTime;
  final String location;
  final DateTime createdAt;
  final DateTime updatedAt;
}
