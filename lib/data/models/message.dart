import '../network/file_download_service.dart';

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
  }): medias = medias ?? [], attachments = attachments ?? [], fileUris = fileUris ?? [];

  final String? id;
  final String? orderId;
  final String? senderUserId;
  final String? receiverUserId;
  final String? message;
  final String? file;
  final String? fileUri; // TODO: Refactor. This field is only used in response not create.
  final List<String> fileUris; // For response only, not used in create
  final String? fileName;
  final String? contentType;
  List<String> attachments;

  List<String> medias;
  String? audio;
  final bool isRead;
  final DateTime? sentTime;

  Future<void> processFileUri() async {
    // TODO: Remove when fileUri field is removed.
    // Handle single fileUri
    if (fileUri != null && fileUri!.isNotEmpty) {
      try {
        final filePath = await FileDownloadService().downloadFile(fileUri!);
        String extension = fileUri!.split('.').last.toLowerCase();

        if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'svg', 'webp'].contains(extension)) {
          medias.add(filePath);
        } else if (['mp3', 'wav', 'aac', 'ogg', 'flac', 'm4a'].contains(extension)) {
          audio = filePath;
        } else {
          attachments.add(filePath);
        }
      } catch (e) {
        throw('Failed to download file: $e');
      }
    }

    // Handle multiple fileUris
    if (fileUris.isNotEmpty) {
      for (final uri in fileUris) {
        if (uri.isEmpty) continue;
        try {
          final filePath = await FileDownloadService().downloadFile(uri);
          String extension = uri.split('.').last.toLowerCase();

          if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'svg', 'webp'].contains(extension)) {
            medias.add(filePath);
          } else if (['mp3', 'wav', 'aac', 'ogg', 'flac', 'm4a'].contains(extension)) {
            audio = filePath;
          } else {
            attachments.add(filePath);
          }
        } catch (e) {
          throw('Failed to download file: $e');
        }
      }
    }
  }

  void processLocalPath(String filePath) {
    String extension = filePath.split('.').last.toLowerCase();

    if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'svg', 'webp'].contains(extension)) {
      medias.add(filePath);
    } else if (['mp3', 'wav', 'aac', 'ogg', 'flac', 'm4a'].contains(extension)) {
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
      sentTime: json['sentTime'] != null
          ? DateTime.tryParse(json['sentTime'] as String)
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