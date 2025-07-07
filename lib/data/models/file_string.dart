class FileString {
  FileString({
    this.file,
    this.fileName,
    this.contentType,
    this.fileUri,
    this.message,
  });

  final String? file; // base64
  final String? fileName;
  final String? contentType;
  final String? fileUri; // only for response
  final String? message;

  factory FileString.fromJson(Map<String, dynamic> json) {
    return FileString(
      file: json['file'],
      fileName: json['fileName'],
      contentType: json['contentType'],
      fileUri: json['fileUri'],
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'file': file,
      'fileName': fileName,
      'contentType': contentType,
      'message': message,
    };
  }
}
