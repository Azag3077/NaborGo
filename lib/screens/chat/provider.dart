import 'dart:convert';
import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mime/mime.dart';

import '../../constants/asset_path.dart';
import '../../data/models/file_string.dart';
import '../../data/models/message.dart';
import '../../data/models/message_dto.dart';
import '../../data/network/api_services/order_messages.dart';
import '../../data/network/api_services/orders.dart';
import '../../data/network/constants.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../../utils/toast.dart';
import '../media_display/models/media.dart';
import '../media_display/page.dart';
import 'chat_hub.dart';
import 'chat_screen_args.dart';
import 'components/message_box.dart';
import 'model.dart';

class _State {
  _State(
      {this.id,
      this.message = '',
      this.emojiShowing = false,
      this.medias = const [],
      this.attachments = const [],
      this.recorderState,
      this.elapsedDuration,
      this.username,
      this.photoFileUri,
      this.isRegularOrder,
      this.isLoading = false});

  final String? id;
  final String message;
  final bool emojiShowing;
  final List<String> medias;
  final List<String> attachments;
  final RecorderState? recorderState;
  final Duration? elapsedDuration;
  final String? username;
  final String? photoFileUri;
  final bool? isRegularOrder;
  final bool isLoading;

  _State copyWith(
      {String? id,
      String? message,
      bool? emojiShowing,
      List<String>? medias,
      List<String>? attachments,
      RecorderState? recorderState,
      Duration? elapsedDuration,
      String? username,
      String? photoFileUri,
      bool? isRegularOrder,
      bool? isLoading}) {
    return _State(
        id: id ?? this.id,
        message: message ?? this.message,
        emojiShowing: emojiShowing ?? this.emojiShowing,
        medias: medias ?? this.medias,
        attachments: attachments ?? this.attachments,
        recorderState: recorderState ?? this.recorderState,
        elapsedDuration: elapsedDuration ?? this.elapsedDuration,
        username: username ?? this.username,
        photoFileUri: photoFileUri ?? this.photoFileUri,
        isRegularOrder: isRegularOrder ?? this.isRegularOrder,
        isLoading: isLoading ?? this.isLoading);
  }
}

class ChatNotifier extends StateNotifier<_State> {
  final ChatHub chatHub;

  ChatNotifier(this.senderUserId, String hubUrl, this.args)
      : chatHub = ChatHub(hubUrl),
        super(_State(attachments: [], medias: [])) {
    _initState();
  }

  final String senderUserId;
  final ChatScreenArgs args;

  final focusNode = FocusNode();
  final scrollController = ScrollController();
  final messageController = TextEditingController();
  final GlobalKey<AnimatedListState> listKey = GlobalKey<AnimatedListState>();
  late ListModel<MessageData> list;

  final audioController = RecorderController()..bitRate = 16000;

  Future<void> _initState() async {
    state = state.copyWith(isLoading: true);
    messageController.addListener(_messageControllerListener);
    audioController.addListener(_audioControllerListener);

    list = ListModel<MessageData>(
      listKey: listKey,
      initialItems: <MessageData>[],
      removedItemBuilder: (MessageData item, _, Animation<double> animation) {
        return ChatBox(animation: animation, item: item);
      },
    );

    if (args.username.isEmpty) {
      final fetchedArgs =
          await OrdersController.getParticipantNameByOrderId(args.orderId);
      state = state.copyWith(
          username: fetchedArgs.username,
          photoFileUri: fetchedArgs.photoFileUri,
          isRegularOrder: fetchedArgs.isRegularOrder);
    } else {
      state = state.copyWith(
          username: args.username,
          photoFileUri: args.photoFileUri,
          isRegularOrder: args.isRegularOrder);
    }

    chatHub.onReceiveMessage((message) async {
      final newMessage = MessageData.fromJson(message);
      await newMessage.processFileUri();
      list.insert(0, newMessage);
    });

    Future<void> reconnectedHandler() async {
      final latestMessage = list.length > 0 ? list[0] : null;
      final latestTimestamp = latestMessage?.sentTime;
      await fetchExistingMessages(after: latestTimestamp);
    }

    chatHub.setOnReconnected(reconnectedHandler);
    chatHub.setOnDisconnected(
        (error) => showToast('Connection lost. Reconnecting...'));

    await chatHub.connect();

    final latestMessage = list.length > 0 ? list[0] : null;
    final latestTimestamp = latestMessage?.sentTime;
    await fetchExistingMessages(after: latestTimestamp);
    
    state = state.copyWith(isLoading: false);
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

  Future<void> fetchExistingMessages({DateTime? after}) async {
    final paginatedData = args.isRegularOrder
        ? await OrderMessagesController.getByVendorOrderId(
            orderId: args.orderId, after: after, pageNumber: 0, pageSize: 40)
        : await OrderMessagesController.getByPostOrderId(
            orderId: args.orderId,
            after: after,
            pageNumber: 0,
            pageSize: 40,
          );

    for (final message in paginatedData.data.reversed) {
      if (!list.contains((m) => m.id == message.id)) {
        list.insert(0, message);
      }
    }
  }

  void onEmoji() {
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
    final List<String> allFilePaths = [];

    // Stop and collect audio recording if active
    if (audioController.isRecording) {
      final String? audioPath = await audioController.stop(true);
      if (audioPath != null) {
        allFilePaths.add(audioPath);
      }
    }

    allFilePaths.addAll(state.attachments);
    allFilePaths.addAll(state.medias);

    // Prepare file payloads
    final List<FileString> files = [];
    for (final filePath in allFilePaths) {
      final base64 = await getFileBase64(filePath);
      final mimeType = lookupMimeType(filePath);
      final fileName = filePath.split('/').last;

      files.add(FileString(
        file: base64,
        contentType: mimeType,
        fileName: fileName,
      ));
    }

    // Only proceed if there's something to send
    if (canSend || files.isNotEmpty) {
      final position = await Geolocator.getCurrentPosition();

      // Generate local optimistic message
      final MessageData localMessage = MessageData(
        orderId: args.orderId,
        senderUserId: senderUserId,
        id: null, // temp, server will assign real ID
        message: state.message,
        sentTime: DateTime.now(),
        status: MessageStatus.pending,
      );

      for (final filePath in allFilePaths) {
        localMessage.processLocalPath(filePath);
      }

      // Insert immediately to UI
      list.insert(0, localMessage);

      // Clear inputs and UI state
      messageController.clear();
      audioController.stop();
      state.attachments.clear();
      state.medias.clear();
      state = state.copyWith();

      // Send to server in background
      final newMessageDto = MessageDto(
        orderId: args.orderId,
        isRegularOrder: args.isRegularOrder,
        message: localMessage.message,
        files: files,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      try {
        await chatHub.sendMessage(newMessageDto.toJson(), sendMessageHubMethod);

        localMessage.status = MessageStatus.sent;
        state = state.copyWith();
      } catch (e) {
        localMessage.status = MessageStatus.failed;
        showToast('Failed to send message. Tap to retry.');
      }
    } else {
      await startAudioRecord();
    }
  }

  Future<void> retryMessage(MessageData message) async {
    message.status = MessageStatus.pending;

    try {
      final position = await Geolocator.getCurrentPosition();

      final List<FileString> files = [];
      for (final path in message.attachments + message.medias) {
        final base64 = await getFileBase64(path);
        final mimeType = lookupMimeType(path);
        final fileName = path.split('/').last;

        files.add(FileString(
          file: base64,
          contentType: mimeType,
          fileName: fileName,
        ));
      }

      final newMessageDto = MessageDto(
        orderId: args.orderId,
        isRegularOrder: args.isRegularOrder,
        message: message.message ?? '',
        files: files,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      await chatHub.sendMessage(newMessageDto.toJson(), sendMessageHubMethod);

      message.status = MessageStatus.sent;
      state = state.copyWith();
      showToast('Message resent successfully');
    } catch (e) {
      message.status = MessageStatus.failed;
      showToast('Retry failed. Tap to try again.');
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
    StateNotifierProvider.family<ChatNotifier, _State, ChatScreenArgs>(
        (ref, args) => ChatNotifier(ref.watch(userProfileProvider)?.id ?? '',
            '$baseUrl$orderMessageChatHub', args));
