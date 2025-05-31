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
    medias,
    this.audio,
    this.isRead = false,
    this.sentTime,
  }): medias = medias ?? [], attachments = attachments ?? [];

  final String? id;
  final String? orderId;
  final String? senderUserId;
  final String? receiverUserId;
  final String? message;
  final String? file;
  final String? fileUri; // TODO: Refactor. This field is only used in response not create.
  final String? fileName;
  final String? contentType;
  List<String> attachments;

  List<String> medias;
  String? audio;
  final bool isRead;
  final DateTime? sentTime;

  Future<void> processFileUri() async {
    if (fileUri == null || fileUri!.isEmpty) {
      return;
    }

    try {
      final filePath = await FileDownloadService().downloadFile(fileUri!);
      String extension = fileUri!.split('.').last.toLowerCase();

      if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'svg', 'webp'].contains(extension)) {
        medias.add(filePath); // Treat as media (image)
      } else if (['mp3', 'wav', 'aac', 'ogg', 'flac', 'm4a'].contains(extension)) {
        audio = filePath;
      } else {
        attachments.add(filePath); // Default to attachment
      }
    } catch (e) {
      throw('Failed to download file: $e');
    }
  }

  void processLocalPath(String filePath) {
    String extension = filePath.split('.').last.toLowerCase();

    if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'svg', 'webp'].contains(extension)) {
      medias.add(filePath!);
    } else if (['mp3', 'wav', 'aac', 'ogg', 'flac', 'm4a'].contains(extension)) {
      audio = filePath;
    } else {
      attachments.add(filePath!);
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