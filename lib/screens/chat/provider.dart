import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/message.dart';
import 'components/message_box.dart';
import 'model.dart';

class _State {
  _State({
    this.message = '',
    this.messages = const [],
  });

  final String message;
  final List<MessageData> messages;

  _State copyWith({String? message, List<MessageData>? messages}) {
    return _State(
      message: message ?? this.message,
      messages: messages ?? this.messages,
    );
  }
}

class ChatNotifier extends StateNotifier<_State> {
  ChatNotifier(this.receiverId) : super(_State()) {
    _initState();
  }

  final String receiverId;
  final String currentUserId = 'Azag';

  final messageController = TextEditingController();
  final GlobalKey<AnimatedListState> listKey = GlobalKey<AnimatedListState>();
  late ListModel<MessageData> list;

  void _initState() {
    messageController.addListener(messageControllerListener);
    list = ListModel<MessageData>(
      listKey: listKey,
      initialItems: <MessageData>[],
      removedItemBuilder: (MessageData item, _, Animation<double> animation) {
        return ChatBox(
          currentUserId: currentUserId,
          animation: animation,
          item: item,
        );
      },
    );
  }

  @override
  void dispose() {
    messageController.dispose();
    messageController.removeListener(messageControllerListener);
    super.dispose();
  }

  void messageControllerListener() =>
      state = state.copyWith(message: messageController.text);

  void onTapProfileImage() {}

  void onCall() {}

  void onAttachment() {}

  void onPhoto() {}

  void onSend() {
    if (state.message.trim().isEmpty) {
      return;
    }

    final text = messageController.text;
    messageController.clear();

    final newMessage = MessageData(
      id: 'id',
      senderId: currentUserId,
      receiverId: 'receiverId',
      text: text,
      // attachment: 'attachment',
      // media: 'media',
      // audio: 'audio',
      sentTime: DateTime.now(),
    );
    final messages = [...state.messages, newMessage];
    state = state.copyWith(messages: messages);
    list.insert(0, newMessage);
  }
}

final chatNotifierProvider =
    StateNotifierProvider.family<ChatNotifier, _State, String>(
        (_, receiverId) => ChatNotifier(receiverId));
