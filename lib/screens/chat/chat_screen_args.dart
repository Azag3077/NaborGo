class ChatScreenArgs {
  const ChatScreenArgs({
    required this.orderId,
    required this.photoFileUri,
    required this.username,
    required this.isRegularOrder
  });

  final String orderId;
  final String? photoFileUri;
  final String username;
  final bool isRegularOrder;

  factory ChatScreenArgs.mapForChatScreen(Map<String, dynamic> json) {
    return ChatScreenArgs(
      isRegularOrder: bool.tryParse(json['IsRegularOrder']?.toLowerCase() ?? '') ?? false,
      orderId: json['OrderId'],
      photoFileUri: json['PhotoFileUri'],
      username: json['Name']
    );
  }
}