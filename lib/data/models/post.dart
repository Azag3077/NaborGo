class Post {
  const Post({
    required this.id,
    required this.title,
    this.content,
    required this.customerName,
    this.customerPhotoFileUri,
    this.distanceAwayInMetres,
    required this.createdAt,
    required this.fileUris,
  });

  final int id;
  final String title;
  final String? content;
  final String customerName;
  final String? customerPhotoFileUri;
  final double? distanceAwayInMetres;
  final DateTime createdAt;
  final List<String> fileUris;

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      customerName: json['customerName'],
      customerPhotoFileUri: json['customerPhotoFileUri'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      // Fixme: By requesting that 'createdAt' is return.
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      fileUris: (json['fileUris'] as List).cast<String>(),
    );
  }
}
