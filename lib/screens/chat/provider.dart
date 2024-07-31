import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/asset_path.dart';
import '../../models/message.dart';
import '../../routers/app_routes.dart';
import '../image_viewer/page.dart';
import 'components/message_box.dart';
import 'model.dart';

class _State {
  _State({
    this.message = '',
    this.medias = const [],
    this.attachments = const [],
  });

  final String message;
  final List<XFile> medias;
  final List<XFile> attachments;

  _State copyWith({
    String? message,
    List<XFile>? medias,
    List<XFile>? attachments,
  }) {
    return _State(
      message: message ?? this.message,
      medias: medias ?? this.medias,
      attachments: attachments ?? this.attachments,
    );
  }
}

class ChatNotifier extends StateNotifier<_State> {
  ChatNotifier(this.receiverId) : super(_State(attachments: [], medias: [])) {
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
        return ChatBox(animation: animation, item: item);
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

  bool get canSend =>
      state.message.trim().isNotEmpty ||
      state.medias.isNotEmpty ||
      state.attachments.isNotEmpty;

  void onTapProfileImage(BuildContext context) {
    pushNamed(
      context,
      AppRoutes.imageViewer.routeName,
      arguments: ImageViewerPageArgs(
        title: 'Glitz Makeup Studio',
        heroTag: 'heroTag',
        images: [Work4MeAssetsPath.chatProfileImg],
      ),
    );
  }

  void onCall() {}

  void onAttachment() {}

  Future<void> onMedia() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.media,
    );

    if (result != null) {
      final medias = state.medias.toList();
      medias.addAll(result.xFiles);
      state = state.copyWith(medias: medias);
    }
  }

  void removeMedia(int index) {
    final medias = state.medias;
    medias.removeAt(index);
    state = state.copyWith(medias: medias);
  }

  void onSend() {
    if (canSend) {
      final newMessage = MessageData(
        id: 'id',
        senderId: currentUserId,
        receiverId: 'receiverId',
        text: state.message,
        attachments: state.attachments.toList(),
        medias: state.medias.toList(),
        // audio: 'audio',
        sentTime: DateTime.now(),
      );

      messageController.clear();
      state.attachments.clear();
      state.medias.clear();
      state = state.copyWith();
      list.insert(0, newMessage);
    }
  }
}

final chatNotifierProviderAz =
    StateNotifierProvider.family<ChatNotifier, _State, String>(
        (_, receiverId) => ChatNotifier(receiverId));
