class MessageData {
  MessageData({
    required this.orderId,
    required this.senderUserId,
    this.receiverUserId,
    this.id,
    this.message = '',
    this.file = '',
    this.fileUri = '',
    this.contentType = '',
    this.fileName = '',
    attachments,
    fileUris,
    medias,
    this.audio,
    this.isRead = false,
    this.sentTime,
    this.status = MessageStatus.sent // default for server messages
  })  : medias = medias ?? [],
        attachments = attachments ?? [],
        fileUris = fileUris ?? [];

  final String? id;
  final String? orderId;
  final String? senderUserId;
  final String? receiverUserId;
  final String? message;
  final String? file;
  final String?
      fileUri; // TODO: Refactor. This field is only used in response not create.
  final List<String> fileUris; // For response only, not used in create
  final String? fileName;
  final String? contentType;
  List<String> attachments;

  List<String> medias;
  String? audio;
  final bool isRead;
  final DateTime? sentTime;
  MessageStatus status;

  Future<void> processFileUri() async {
    // Handle multiple fileUris
    if (fileUris.isNotEmpty) {
      for (final uri in fileUris) {
        try {
          String extension = uri.split('.').last.toLowerCase();

          if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'svg', 'webp']
              .contains(extension)) {
            medias.add(uri);
          } else if (['mp3', 'wav', 'aac', 'ogg', 'flac', 'm4a']
              .contains(extension)) {
            audio = uri;
          } else {
            attachments.add(uri);
          }
        } catch (e) {
          throw ('Failed to download file: $e');
        }
      }
    }
  }

  void processLocalPath(String filePath) {
    String extension = filePath.split('.').last.toLowerCase();

    if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'svg', 'webp']
        .contains(extension)) {
      medias.add(filePath);
    } else if (['mp3', 'wav', 'aac', 'ogg', 'flac', 'm4a']
        .contains(extension)) {
      audio = filePath;
    } else {
      attachments.add(filePath);
    }
  }

  factory MessageData.fromJson(Map<String, dynamic> json) {
    return MessageData(
      id: json['id'] as String,
      orderId: json['orderId'] as String?,
      senderUserId: json['senderUserId'] as String,
      receiverUserId: json['receiverUserId'] as String?,
      message: json['message'] as String? ?? '',
      fileUri: json['fileUri'],
      fileUris: (json['fileUris'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      isRead: json['isRead'] as bool? ?? false,
      status: MessageStatus.sent, // All server messages are "sent"
      sentTime: json['createdOn'] != null
          ? DateTime.tryParse(json['createdOn'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'senderUserId': senderUserId,
      'file': file,
      'fileUri': fileUri,
      'fileUris': fileUris,
      'fileName': fileName,
      'contentType': contentType,
      'receiverId': receiverUserId,
      'message': message,
      'attachments': attachments,
      'medias': medias,
      'audio': audio,
      'sentTime': sentTime?.toIso8601String(),
    };
  }
}


enum MessageStatus {
  pending,   // Just sent locally
  sent,      // Successfully sent to server
  failed,    // Sending failed (e.g. due to connectivity)
}