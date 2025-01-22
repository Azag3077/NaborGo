import 'dart:convert';
import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:work4me/screens/chat/chat_hub.dart';
import 'package:mime/mime.dart';

import '../../constants/asset_path.dart';
import '../../data/models/message.dart';
import '../../data/network/api_services/order-messages.dart';
import '../../data/network/constants.dart';
import '../../data/network/dio_client.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../../utils/toast.dart';
import '../media_display/models/media.dart';
import '../media_display/page.dart';
import 'components/message_box.dart';
import 'model.dart';

class _State {
  _State({
    this.message = '',
    this.emojiShowing = false,
    this.medias = const [],
    this.attachments = const [],
    this.recorderState,
    this.elapsedDuration,
  });

  final String message;
  final bool emojiShowing;
  final List<String> medias;
  final List<String> attachments;
  final RecorderState? recorderState;
  final Duration? elapsedDuration;

  _State copyWith({
    String? message,
    bool? emojiShowing,
    List<String>? medias,
    List<String>? attachments,
    RecorderState? recorderState,
    Duration? elapsedDuration,
  }) {
    return _State(
      message: message ?? this.message,
      emojiShowing: emojiShowing ?? this.emojiShowing,
      medias: medias ?? this.medias,
      attachments: attachments ?? this.attachments,
      recorderState: recorderState ?? this.recorderState,
      elapsedDuration: elapsedDuration ?? this.elapsedDuration,
    );
  }
}

class ChatNotifier extends StateNotifier<_State> {
  final ChatHub chatHub;

  ChatNotifier(this.orderId, String hubUrl, this.currentUserId)
      : chatHub = ChatHub(hubUrl),
        super(_State(attachments: [], medias: [])) {
    _initState();
  }

  final String orderId;
  final String? currentUserId;

  final focusNode = FocusNode();
  final scrollController = ScrollController();
  final messageController = TextEditingController();
  final GlobalKey<AnimatedListState> listKey = GlobalKey<AnimatedListState>();
  late ListModel<MessageData> list;

  final audioController = RecorderController()..bitRate = 16000;

  Future<void> _initState() async {
    messageController.addListener(_messageControllerListener);
    audioController.addListener(_audioControllerListener);
    list = ListModel<MessageData>(
      listKey: listKey,
      initialItems: <MessageData>[],
      removedItemBuilder: (MessageData item, _, Animation<double> animation) {
        return ChatBox(animation: animation, item: item);
      },
    );

    await fetchExistingMessages();

    await chatHub.connect();
    chatHub.onReceiveMessage((message) async {
      final newMessage = MessageData.fromJson(message);
      await newMessage.processFileUri();
      list.insert(0, newMessage);
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    messageController.dispose();
    audioController.dispose();
    focusNode.dispose();
    messageController.removeListener(_messageControllerListener);
    audioController.removeListener(_audioControllerListener);
    chatHub.disconnect();
    super.dispose();
  }

  void _messageControllerListener() =>
      state = state.copyWith(message: messageController.text);

  void _audioControllerListener() {
    state = state.copyWith(
      recorderState: audioController.recorderState,
      elapsedDuration: audioController.elapsedDuration,
    );
  }

  Future<void> fetchExistingMessages() async {
    try {
      final paginatedData = await OrderMessagesController.getByOrderId(
        orderId: orderId,
        pageNumber: 0,
        pageSize: 40,
      );
      
      for (final message in paginatedData.data) {
        list.insert(list.length, message);
      }
      
    } catch (error) {
      showToast('Error fetching messages');
    }
  }

  void onEmoji(BuildContext context) {
    focusNode.unfocus();
    // Simulating a delay to ensure the keyboard is dismissed before showing the emoji picker
    state = state.copyWith(emojiShowing: !state.emojiShowing);
    Future.delayed(const Duration(milliseconds: 100), () {
      // Show emoji picker
    });
  }

  void onTapTextField() {
    state = state.copyWith(emojiShowing: false);
    Future.delayed(const Duration(milliseconds: 200), () {
      // Show emoji picker
    });
  }

  bool get canSend =>
      state.message.trim().isNotEmpty ||
      state.medias.isNotEmpty ||
      state.attachments.isNotEmpty;

  void onTapProfileImage(BuildContext context) {
    pushNamed(
      context,
      AppRoutes.mediaDisplay.routeName,
      arguments: MediaDisplayPageArgs(
        heroTag: 'heroTag',
        medias: <Media>[
          Media(
            title: 'Glitz Makeup Studio',
            path: Work4MeAssetsPath.chatProfileImg,
          ),
        ],
      ),
    );
  }

  void onCall() {}

  Future<void> onAttachment() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);

    if (result != null) {
      state = state.copyWith(
          attachments: result.xFiles.map((file) => file.path).toList());

      onSend();
    }
  }

  Future<void> onMedia() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.media,
    );

    if (result != null) {
      final medias = state.medias.toList();
      medias.addAll(result.xFiles.map((file) => file.path));
      state = state.copyWith(medias: medias);
    }
  }

  void removeMedia(int index) {
    final medias = state.medias;
    medias.removeAt(index);
    state = state.copyWith(medias: medias);
  }

  Future<void> onSend() async {
    String? selectedFilePath;

    if (audioController.isRecording) {
      selectedFilePath = await audioController.stop(true);
    }

    // If no audio is recorded, check attachments or media
    if (selectedFilePath == null && state.attachments.isNotEmpty) {
      selectedFilePath = state.attachments.first; // Use the first attachment
    } else if (selectedFilePath == null && state.medias.isNotEmpty) {
      selectedFilePath = state.medias.first; // Use the first media
    }

    if (canSend || selectedFilePath != null) {
      final newMessage = MessageData(
        orderId: orderId,
        senderId: currentUserId,
        file: await getFileBase64(selectedFilePath),
        fileName: selectedFilePath?.split('/').last,
        contentType: selectedFilePath != null ? lookupMimeType(selectedFilePath) : null,
        message: state.message
      );

       try {
          await chatHub.sendMessage(newMessage.toJson());
        } catch (e) {
          showToast('Failed to send message');
          return;
      }

      messageController.clear();
      audioController.stop();
      state.attachments.clear();
      state.medias.clear();
      state = state.copyWith();
      if (selectedFilePath != null) {
        newMessage.processLocalPath(selectedFilePath);
      }
      list.insert(0, newMessage);
    } else {
      startAudioRecord();
    }
  }

  Future<void> deleteRecording() async => await audioController.stop(true);

  void pauseOrResumeRecord() => audioController.isRecording
      ? audioController.pause()
      : audioController.record();

  Future<void> startAudioRecord() async {
    if (!await audioController.checkPermission()) {
      showToast('Audio permission not granted');
      return;
    }
    await audioController.record();
  }

  Future<String?> getFileBase64(String? filePath) async {
    String? base64File;

    if (filePath != null) {
      final file = File(filePath);
      if (await file.exists()) {
        final fileBytes = await file.readAsBytes();
        base64File = base64Encode(fileBytes);
      }
    }

    return base64File;
  }

}

final chatNotifierProvider =
    StateNotifierProvider.family<ChatNotifier, _State, String>(
        (ref, receiverId) => ChatNotifier(receiverId, '$baseUrl$chatHub', ref.watch(userProfileProvider)?.id));

final chatNotifierProvider1 =
    StateNotifierProvider.family<ChatNotifier, _State, String>(
        (ref, receiverId) => ChatNotifier(receiverId, 'https://bb85-2c0f-2a80-72-8b10-f154-a21c-62a-9d40.ngrok-free.app/chatHub', ref.watch(userProfileProvider)?.id));