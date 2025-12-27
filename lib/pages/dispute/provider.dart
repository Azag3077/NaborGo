import 'dart:convert';
import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mime/mime.dart';

import '../../data/models/file_string.dart';
import '../../data/models/message.dart';
import '../../data/models/message_dto.dart';
import '../../data/network/api_services/dispute.dart';
import '../../data/network/constants.dart';
import '../../routers/router.dart';
import '../../screens/chat/chat_hub.dart';
import '../../screens/chat/components/message_box.dart';
import '../../screens/chat/model.dart';
import '../../screens/image_viewer/page.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';

class _State {
  _State({
    this.id,
    this.message = '',
    this.emojiShowing = false,
    this.medias = const [],
    this.attachments = const [],
    this.recorderState,
    this.elapsedDuration,
    this.disputeData,
  });

  final String? id;
  final String message;
  final bool emojiShowing;
  final List<String> medias;
  final List<String> attachments;
  final RecorderState? recorderState;
  final Duration? elapsedDuration;
  final DisputeResponse? disputeData;

  _State copyWith({
    String? id,
    String? message,
    bool? emojiShowing,
    List<String>? medias,
    List<String>? attachments,
    RecorderState? recorderState,
    Duration? elapsedDuration,
    DisputeResponse? disputeData,
  }) {
    return _State(
      id: id ?? this.id,
      message: message ?? this.message,
      emojiShowing: emojiShowing ?? this.emojiShowing,
      medias: medias ?? this.medias,
      attachments: attachments ?? this.attachments,
      recorderState: recorderState ?? this.recorderState,
      elapsedDuration: elapsedDuration ?? this.elapsedDuration,
      disputeData: disputeData ?? this.disputeData,
    );
  }
}

class ChatNotifier extends StateNotifier<_State> {
  ChatNotifier(
    this.ref,
    this.senderUserId,
    String hubUrl,
    this.args,
  )   : chatHub = ChatHub(hubUrl),
        super(_State(attachments: [], medias: [])) {
    _initState();
  }

  final Ref ref;
  final ChatHub chatHub;
  final String senderUserId;
  final (String, bool) args;
  late final _orderId = args.$1;
  late final _isPost = args.$2;
  final List<MessageData> _pendingInserts = [];
  bool _hasAnimatedList = false;
  Position? _position;

  final focusNode = FocusNode();
  final scrollController = ScrollController();
  final messageController = TextEditingController();
  final GlobalKey<AnimatedListState> listKey = GlobalKey<AnimatedListState>();
  late ListModel<MessageData> list;

  final audioController = RecorderController()..bitRate = 16000;

  Future<void> _initState() async {
    _getUserCurrentPosition();
    ref.onResume(_onResume);

    messageController.addListener(_messageControllerListener);
    audioController.addListener(_audioControllerListener);
    list = ListModel<MessageData>(
      listKey: listKey,
      initialItems: <MessageData>[],
      removedItemBuilder: (MessageData item, _, Animation<double> animation) {
        return ChatBox(animation: animation, item: item);
      },
    );

    Future<void> reconnectedHandler() async {
      final latestMessage = list.length > 0 ? list[0] : null;
      final latestTimestamp = latestMessage?.sentTime;
      await fetchExistingMessages(after: latestTimestamp);
    }

    chatHub.setOnReconnected(reconnectedHandler);
    chatHub.setOnDisconnected((error) {
      /* showSnackBar(
        'Connection lost. Reconnecting...',
        SnackBarType.error,
      ); */
    });

    chatHub.onReceiveMessage((message) async {
      final newMessage = MessageData.fromJson(message);
      await newMessage.processFileUri();
      list.insert(0, newMessage);
    });

    await chatHub.connect();

    final latestMessage = list.length > 0 ? list[0] : null;
    final latestTimestamp = latestMessage?.sentTime;
    await fetchExistingMessages(after: latestTimestamp);
  }

  Future<Position> _getUserCurrentPosition() async =>
      _position = await Geolocator.getCurrentPosition();

  void _onResume() => fetchExistingMessages();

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

  void registerAnimatedListReady() {
    _hasAnimatedList = true;
    for (final msg in _pendingInserts.reversed) {
      list.insert(0, msg);
    }
    _pendingInserts.clear();
  }

  Future<void> fetchExistingMessages({DateTime? after}) async {
    final disputeData = await DisputeController.getDisputeData(
      id: _orderId,
      isPost: _isPost,
      // after: after,
      pageNumber: 0,
      pageSize: 40,
    );
    if (!mounted) return;
    state = state.copyWith(disputeData: disputeData);
    for (final message in disputeData.messages.data.reversed) {
      if (!list.contains((m) => m.id == message.id)) {
        if (_hasAnimatedList) {
          list.insert(0, message);
        } else {
          _pendingInserts.add(message);
        }
      }
    }
  }

  void onEmoji([bool? value]) {
    state = state.copyWith(emojiShowing: value ?? !state.emojiShowing);
    if (state.emojiShowing) {
      focusNode.unfocus();
    } else {
      focusNode.requestFocus();
    }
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

    if (canSend || files.isNotEmpty) {
      _position ??= await _getUserCurrentPosition();
      
      // Validate coordinates - if latitude equals longitude, likely invalid
      double? latitude = _position!.latitude;
      double? longitude = _position!.longitude;
      if (latitude == longitude) {
        latitude = null;
        longitude = null;
      }
      
      final newMessageDto = MessageDto(
        orderId: _orderId,
        message: state.message,
        files: files,
        latitude: latitude,
        longitude: longitude,
        isRegularOrder: !_isPost,
      );

      try {
        await chatHub.sendMessage(newMessageDto.toJson(), sendMessageHubMethod);
      } catch (e) {
        showSnackBar(
          'Failed to send message',
          SnackBarType.error,
        );
        return;
      }

      final newMessage = MessageData(
        orderId: _orderId,
        senderUserId: senderUserId,
        id: null,
        message: state.message,
        sentTime: DateTime.now(),
      );

      // Reset UI state
      messageController.clear();
      audioController.stop();
      state.attachments.clear();
      state.medias.clear();
      state = state.copyWith();

      for (final filePath in allFilePaths) {
        newMessage.processLocalPath(filePath);
      }

      list.insert(0, newMessage);

      _getUserCurrentPosition();
    } else {
      startAudioRecord(); // fallback to recording if nothing to send
    }
  }

  Future<void> deleteRecording() async => await audioController.stop(true);

  void pauseOrResumeRecord() => audioController.isRecording
      ? audioController.pause()
      : audioController.record();

  Future<void> startAudioRecord() async {
    if (!await audioController.checkPermission()) {
      showSnackBar('Audio permission not granted');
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

  void showImages(BuildContext context, List<String> files, String file) {
    final index = files.indexOf(file);
    final page = PhotoPreviewPage(imageUrls: files, initialIndex: index);
    navigateWithFade(context, page);
  }
}

final disputePageFutureProvider =
    StateNotifierProvider.family<ChatNotifier, _State, (String, bool)>(
        (ref, args) {
  final userId = ref.watch(userProfileProvider)?.id ?? '';
  final effectiveBaseUrl = getEffectiveBaseUrl();
  final url = '$effectiveBaseUrl$orderDisputeMessageChatHub';
  return ChatNotifier(ref, userId, url, args);
});
