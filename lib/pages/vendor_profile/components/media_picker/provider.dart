import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/extensions/string.dart';
import '../../../../routers/app_routes.dart';
import '../../../../screens/image_viewer/page.dart';
import '../../../../utils/snack_bar.dart';

Future<int> _getNetworkImageSizeInBytes(String imageUrl) async {
  if (imageUrl.isNotUrl) return await File(imageUrl).length();

  final dio = Dio();

  try {
    final response = await dio.head(imageUrl);

    final contentLength =
        response.headers.value(HttpHeaders.contentLengthHeader);

    if (contentLength != null) return int.parse(contentLength);

    // fallback: download full image
    final fullResponse = await dio.get<List<int>>(
      imageUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    return fullResponse.data?.length ?? 0;
  } catch (e) {
    return 0;
  }
}

final mediaHeaderFutureProvider = FutureProvider.family<int, String>(
    (_, url) => _getNetworkImageSizeInBytes(url));

final mediaPickerStateProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.isOpened = false,
    this.filePaths = const {},
  });

  final Set<String> filePaths;
  final bool isOpened;

  _State copyWith({
    bool? isOpened,
    Set<String>? filePaths,
  }) {
    return _State(
      isOpened: isOpened ?? this.isOpened,
      filePaths: filePaths ?? this.filePaths,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  bool _isPicking = false;
  int _maxMediaLength = 6;

  @override
  _State build() => const _State();

  void initialize(Set<String>? images, int maxLength) {
    state = state.copyWith(filePaths: images);
    _maxMediaLength = maxLength;
  }

  void onOpened() => state = state.copyWith(isOpened: true);

  void onCanceled() => state = state.copyWith(isOpened: false);

  void onSelected(int key, ValueChanged<Set<String>>? onChanged) =>
      key == 0 ? _takePicture(onChanged) : _openFilePicker(onChanged);

  Future<void> _openFilePicker(ValueChanged<Set<String>>? onChanged) async {
    if (_isPicking || !_canPickMoreMedia()) return;

    late final List<XFile> result;

    _isPicking = true;
    if (_maxMediaLength > 1) {
      result = await ImagePicker().pickMultiImage();
    } else {
      final r = await ImagePicker().pickImage(source: ImageSource.gallery);
      result = [if (r != null) r];
    }
    _isPicking = false;

    final lst = [...state.filePaths, ...result.map((e) => e.path)];

    if (lst.length > _maxMediaLength) {
      showSnackBar('Can not upload more than $_maxMediaLength media');
    }

  final filePaths = lst.sublist(0, min(_maxMediaLength, lst.length));

  // Always update local preview state so the picker shows selected items.
  state = state.copyWith(filePaths: filePaths.toSet());

  // Notify parent if it provided a callback.
  if (onChanged != null) onChanged.call(filePaths.toSet());
  }

  Future<void> _takePicture(ValueChanged<Set<String>>? onChanged) async {
    if (_isPicking || !_canPickMoreMedia()) return;

    _isPicking = true;
    final result = await ImagePicker().pickImage(source: ImageSource.camera);
    _isPicking = false;

  if (result == null) return;

  final lst = [...state.filePaths, result.path];
  final filePaths = lst.sublist(0, min(_maxMediaLength, lst.length));

  // Update local preview state first, then notify parent.
  state = state.copyWith(filePaths: filePaths.toSet());
  if (onChanged != null) onChanged.call(filePaths.toSet());
  }

  bool _canPickMoreMedia() {
    if (state.filePaths.length < _maxMediaLength) return true;

    showSnackBar('Can not upload more than $_maxMediaLength media');
    return false;
  }

  void removeImage(String image) {
    state.filePaths.remove(image);
    state = state.copyWith(filePaths: {...state.filePaths});
  }

  void previewImage(BuildContext context, String image) =>
      navigateWithFade(context, PhotoPreviewPage(imageUrls: [image]));
}
