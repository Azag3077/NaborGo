import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

import '../../data/models/file_string.dart';
import '../../data/models/message.dart';
import '../../data/models/message_dto.dart';
import '../../data/network/api_services/order_messages.dart';
import '../../data/network/api_services/orders.dart';
import '../../data/network/constants.dart';
import '../../data/network/image_compression_helper.dart';
import '../../pages/order_details/regular/customer/unread_chat_count_notifier.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';
import '../image_viewer/page.dart';
import 'chat_hub.dart';
import 'chat_screen_args.dart';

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
      this.isLoading = false,
      this.isRefreshing = false,
      this.messages = const []});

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
  final bool isRefreshing;
  final List<MessageData> messages;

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
      bool? isLoading,
      bool? isRefreshing,
      List<MessageData>? messages}) {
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
        isLoading: isLoading ?? this.isLoading,
        isRefreshing: isRefreshing ?? this.isRefreshing,
        messages: messages ?? this.messages);
  }
}

class ChatNotifier extends StateNotifier<_State> {
  final ChatHub chatHub;

  ChatNotifier(this.senderUserId, String hubUrl, this.args, this._ref)
      : chatHub = ChatHub(hubUrl),
        super(_State(attachments: [], medias: [])) {
    _initState();
  }

  final String senderUserId;
  final Ref _ref;
  final ChatScreenArgs args;
  Timer? _retryTimer;
  final List<MessageData> _pendingRetryMessages = [];

  final focusNode = FocusNode();
  final scrollController = ScrollController();
  final messageController = TextEditingController();
  final GlobalKey<AnimatedListState> listKey = GlobalKey<AnimatedListState>();

  //late ListModel<MessageData> list;

  final audioController = RecorderController()..bitRate = 16000;

  Future<void> _initState() async {
    _ref.onResume(_onResume);
    _clearUnreadChatCount();
    startRetryPolling();
    state = state.copyWith(isLoading: true);
    messageController.addListener(_messageControllerListener);
    audioController.addListener(_audioControllerListener);

    if (args.username.isEmpty) {
      final fetchedArgs =
          await OrdersController.getParticipantNameByOrderId(args.orderId);
      state = state.copyWith(
        username: fetchedArgs.username,
        photoFileUri: fetchedArgs.photoFileUri,
        isRegularOrder: fetchedArgs.isRegularOrder,
      );
    } else {
      state = state.copyWith(
        username: args.username,
        photoFileUri: args.photoFileUri,
        isRegularOrder: args.isRegularOrder,
      );
    }

    chatHub.onReceiveMessage((message) async {
      // Check if provider is still mounted before processing
      if (!mounted) return;
      
      final newMessage = MessageData.fromJson(message);
      await newMessage.processFileUri();
      // Check again after async operation
      if (!mounted) return;
      
      // Check if this is our pending message that backend is broadcasting back
      final pendingIndex = state.messages.indexWhere((m) =>
        m.id == null &&
        m.senderUserId == newMessage.senderUserId &&
        m.message == newMessage.message &&
        m.status == MessageStatus.pending &&
        m.sentTime != null &&
        newMessage.sentTime != null &&
        m.sentTime!.difference(newMessage.sentTime!).abs().inSeconds < 10
      );
      
      if (pendingIndex != -1) {
        final updatedMessages = List<MessageData>.from(state.messages);
        updatedMessages[pendingIndex].id = newMessage.id;
        updatedMessages[pendingIndex].status = MessageStatus.sent;
        state = state.copyWith(messages: updatedMessages);
      } else {
        // New message from others or message we don't have yet
        final exists = state.messages.any((m) => m.id == newMessage.id);
        if (!exists) { 
          state = state.copyWith(messages: [newMessage, ...state.messages]);
          
          // Auto-scroll to bottom if it's our own message
          if (newMessage.senderUserId == senderUserId) {
            _scrollToBottom();
          }
        }
      }
    });

    Future<void> reconnectedHandler() async {
      if (!mounted) return;
      final latestTimestamp =
          state.messages.isNotEmpty ? state.messages.first.sentTime : null;
      await fetchExistingMessages(after: latestTimestamp);
    }

    chatHub.setOnReconnected(reconnectedHandler);
    chatHub.setOnDisconnected((error) {
      /* showSnackBar(
        'Connection lost. Reconnecting...',
        SnackBarType.error,
      ); */
    });

    await chatHub.connect();

    final latestTimestamp =
        state.messages.isNotEmpty ? state.messages.first.sentTime : null;
    await fetchExistingMessages(after: latestTimestamp);

    state = state.copyWith(isLoading: false);
  }

  Future<void> _onResume() async {
    final latestTimestamp =
        state.messages.isNotEmpty ? state.messages.first.sentTime : null;
    await fetchExistingMessages(after: latestTimestamp);
    _clearUnreadChatCount();
  }

  void _clearUnreadChatCount() =>
      _ref.read(unreadOrderChatCountProvider.notifier).reset(args.orderId);

  void _scrollToBottom() {
    if (scrollController.hasClients) {
      // Use a small delay to ensure the message is rendered first
      Future.delayed(const Duration(milliseconds: 100), () {
        if (scrollController.hasClients) {
          scrollController.animateTo(
            0.0, // In reverse list, 0 is the bottom (newest messages)
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    messageController.dispose();
    audioController.dispose();
    focusNode.dispose();
    messageController.removeListener(_messageControllerListener);
    audioController.removeListener(_audioControllerListener);
    _retryTimer?.cancel();
    chatHub.disconnect();
    super.dispose();
  }

  void _messageControllerListener() {
    state = state.copyWith(message: messageController.text);
  }

  void _audioControllerListener() {
    state = state.copyWith(
      recorderState: audioController.recorderState,
      elapsedDuration: audioController.elapsedDuration,
    );
  }

  Future<void> fetchExistingMessages({DateTime? after}) async {
    // Convert to UTC for PostgreSQL compatibility
    final utcAfter = after?.toUtc();
    
    final paginatedData = args.isRegularOrder
        ? await OrderMessagesController.getByVendorOrderId(
            orderId: args.orderId,
            after: utcAfter,
            pageNumber: 0,
            pageSize: 40,
          )
        : await OrderMessagesController.getByPostOrderId(
            orderId: args.orderId,
            after: utcAfter,
            pageNumber: 0,
            pageSize: 40,
          );

    final List<MessageData> updatedMessages = List.from(state.messages);

    for (final message in paginatedData.data.reversed) {
      final exists = updatedMessages.any((m) => m.id == message.id);
      if (!exists) {
        updatedMessages.insert(0, message);
      }
    }

    state = state.copyWith(messages: updatedMessages);
  }

  Future<void> refreshMessages() async {
    if (state.isRefreshing) return;
    
    try {
      state = state.copyWith(isRefreshing: true);
      
      // Fetch fresh messages from backend
      final paginatedData = args.isRegularOrder
          ? await OrderMessagesController.getByVendorOrderId(
              orderId: args.orderId,
              pageNumber: 0,
              pageSize: 40,
            )
          : await OrderMessagesController.getByPostOrderId(
              orderId: args.orderId,
              pageNumber: 0,
              pageSize: 40,
            );

      // Replace messages with fresh data (API returns in descending order - newest first)
      state = state.copyWith(
        messages: paginatedData.data,
        isRefreshing: false,
      );
    } catch (e) {
      state = state.copyWith(isRefreshing: false);
      showSnackBar(
        'Failed to refresh messages',
        SnackBarType.error,
      );
    }
  }

  void onEmoji([bool? value]) {
    focusNode.unfocus();
    state = state.copyWith(emojiShowing: value ?? !state.emojiShowing);
  }

  void onTapTextField() {
    state = state.copyWith(emojiShowing: false);
  }

  bool get canSend =>
      state.message.trim().isNotEmpty ||
      state.medias.isNotEmpty ||
      state.attachments.isNotEmpty;

  void onTapProfileImage(BuildContext context) {
    if (args.photoFileUri == null) return;
    navigateWithFade(
        context, PhotoPreviewPage(imageUrls: [args.photoFileUri!]));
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
    final result = await ImagePicker().pickImage(source: ImageSource.camera);
    if (result != null) {
      final medias = state.medias.toList();
      medias.add(result.path);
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

    final List<FileString> files =
        await _buildFilePayloadsFromPaths(allFilePaths);

    if (canSend || files.isNotEmpty) {
      final position = await Geolocator.getCurrentPosition();

      final MessageData localMessage = MessageData(
        orderId: args.orderId,
        senderUserId: senderUserId,
        id: null,
        message: state.message,
        sentTime: DateTime.now().toUtc(),
        status: MessageStatus.pending,
      );

      for (final filePath in allFilePaths) {
        localMessage.processLocalPath(filePath);
      }

      // Add message immediately as pending
      //state = state.copyWith(messages: [localMessage, ...state.messages]);

      messageController.clear();
      audioController.stop();
      state = state.copyWith(
        attachments: [],
        medias: [],
        message: '',
      );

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
        // Backend will broadcast back with ID, onReceiveMessage will update status to sent
      } catch (e) {
        localMessage.status = MessageStatus.failed;
        _pendingRetryMessages.add(localMessage);
        state = state.copyWith();
        /* showSnackBar(
          'Failed to send message. Will retry automatically.',
          SnackBarType.error,
        ); */
      }
    } else {
      await startAudioRecord();
    }
  }

  Future<List<FileString>> _buildFilePayloads(MessageData message) async {
    final List<String> paths = [...message.attachments, ...message.medias];
    return _buildFilePayloadsFromPaths(paths);
  }

  Future<List<FileString>> _buildFilePayloadsFromPaths(
      List<String> paths) async {
    final List<FileString> files = [];
    for (final path in paths) {
      // Compress images before converting to base64
      String finalPath = path;
      if (ImageCompressionHelper.isImageFile(path)) {
        finalPath = await ImageCompressionHelper.compressImageIfNeeded(
          path,
          maxSizeInMB: 1.0,
          quality: 85,
        );
      }
      
      final base64 = await getFileBase64(finalPath);
      final mimeType = lookupMimeType(path);
      final fileName = path.split('/').last;
      files.add(FileString(
        file: base64,
        contentType: mimeType,
        fileName: fileName,
      ));
    }
    return files;
  }

  void startRetryPolling() {
    _retryTimer?.cancel();
    _retryTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      if (_pendingRetryMessages.isEmpty) return;
      try {
        await Geolocator.getCurrentPosition();
        await _retryFailedMessages();
      } catch (_) {}
    });
  }

  Future<void> _retryFailedMessages() async {
    if (_pendingRetryMessages.isEmpty) return;
    final List<MessageData> retryList = List.from(_pendingRetryMessages);
    _pendingRetryMessages.clear();
    for (final message in retryList) {
      try {
        final files = await _buildFilePayloads(message);
        final position = await Geolocator.getCurrentPosition();
        final dto = MessageDto(
          orderId: message.orderId!,
          isRegularOrder: args.isRegularOrder,
          message: message.message,
          files: files,
          latitude: position.latitude,
          longitude: position.longitude,
        );
        await chatHub.sendMessage(dto.toJson(), sendMessageHubMethod);
        // Backend will broadcast back, onReceiveMessage will update to sent
      } catch (_) {
        message.status = MessageStatus.failed;
        _pendingRetryMessages.add(message);
      }
    }
    state = state.copyWith();
  }

  Future<void> retryMessage(MessageData message) async {
    message.status = MessageStatus.pending;
    try {
      final position = await Geolocator.getCurrentPosition();
      final files = await _buildFilePayloads(message);
      final dto = MessageDto(
        orderId: args.orderId,
        isRegularOrder: args.isRegularOrder,
        message: message.message ?? '',
        files: files,
        latitude: position.latitude,
        longitude: position.longitude,
      );
      await chatHub.sendMessage(dto.toJson(), sendMessageHubMethod);
      // Backend will broadcast back, onReceiveMessage will update to sent
      state = state.copyWith();
      showSnackBar(
        'Sending message...',
        SnackBarType.success,
      );
    } catch (e) {
      message.status = MessageStatus.failed;
      showSnackBar(
        'Retry failed. Tap to try again.',
        SnackBarType.error,
      );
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
    if (filePath == null) return null;
    final file = File(filePath);
    if (!await file.exists()) return null;
    final fileBytes = await file.readAsBytes();
    return base64Encode(fileBytes);
  }
}

final chatNotifierProvider =
    StateNotifierProvider.family<ChatNotifier, _State, ChatScreenArgs>(
  (ref, args) {
    final effectiveBaseUrl = getEffectiveBaseUrl();
    return ChatNotifier(
      ref.watch(userProfileProvider)?.id ?? '',
      '$effectiveBaseUrl$orderMessageChatHub',
      args,
      ref,
    );
  },
);
