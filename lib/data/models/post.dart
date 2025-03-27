class Post {
  const Post({
    required this.id,
    required this.title,
    required this.content,
    required this.customerName,
    required this.customerPhotoFileUri,
    required this.distanceAwayInMetres,
    required this.fileUri,
  });

  final int id;
  final String title;
  final String content;
  final String customerName;
  final String customerPhotoFileUri;
  final int distanceAwayInMetres;
  final String fileUri;

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      customerName: json['customerName'],
      customerPhotoFileUri: json['customerPhotoFileUri'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      fileUri: json['fileUri'],
    );
  }
}
