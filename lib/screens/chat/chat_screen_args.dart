class ChatScreenArgs {
  const ChatScreenArgs(
      {required this.orderId,
      required this.photoFileUri,
      required this.username,
      required this.isRegularOrder,
      this.phoneNumber});

  final String orderId;
  final String? photoFileUri;
  final String username;
  final bool isRegularOrder;
  final String? phoneNumber;

  factory ChatScreenArgs.mapForChatScreen(Map<String, dynamic> json) {
    return ChatScreenArgs(
        isRegularOrder:
            bool.tryParse(json['IsRegularOrder']?.toLowerCase() ?? '') ?? false,
        orderId: json['OrderId'],
        photoFileUri: json['PhotoFileUri'],
        username: json['Name']);
  }

  factory ChatScreenArgs.fromJson(Map<String, dynamic> json) {
    return ChatScreenArgs(
        orderId: json['orderId'] ?? '',
        photoFileUri: json['photoFileUri'] as String?,
        username: json['name'],
        isRegularOrder: json['isRegularOrder'] as bool,
        phoneNumber: json['phoneNumber'] as String?);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatScreenArgs &&
          runtimeType == other.runtimeType &&
          orderId == other.orderId;

  @override
  int get hashCode => orderId.hashCode;
}