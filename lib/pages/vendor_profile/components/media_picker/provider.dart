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

final mediaPickerStateProvider = AutoDisposeNotifierProvider.family<
  _Notifier, _State, String>(_Notifier.new);

class _State {
  const _State({
    this.filePaths = const {},
    this.isOpened = false,
  });

  final Set<String> filePaths;
  final bool isOpened;

  _State copyWith({
    Set<String>? filePaths,
    bool? isOpened,
  }) {
    return _State(
      filePaths: filePaths ?? this.filePaths,
      isOpened: isOpened ?? this.isOpened,
    );
  }
}

class _Notifier extends AutoDisposeFamilyNotifier<_State, String> {
  bool _isPicking = false;
  int _maxMediaLength = 6;
  CameraDevice _preferredCameraDevice = CameraDevice.rear;
  late final String _id;

  @override
  _State build(String id) {
    _id = id;
    return const _State();
  }

  void initialize(Set<String>? images, int maxLength, CameraDevice preferredCameraDevice) {
    state = state.copyWith(filePaths: images ?? {});
    _maxMediaLength = maxLength;
    _preferredCameraDevice = preferredCameraDevice;
    // Debug: log initialization for this family instance
  debugPrint('mediaPicker[$_id] initialize: images=${(images ?? {}).length}, max=$_maxMediaLength, camera=$_preferredCameraDevice');
  }

  void onOpened() {
    state = state.copyWith(isOpened: true);
  }

  void onCanceled() {
    state = state.copyWith(isOpened: false);
  }

  void onSelected(int key, ValueChanged<Set<String>>? onChanged) async =>
      key == 0 ? await _takePicture(onChanged) : await _openFilePicker(onChanged);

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

    if (result.isEmpty) return;

    final current = _maxMediaLength == 1 ? <String>{} : state.filePaths;
    final lst = [...current, ...result.map((e) => e.path)];

    if (lst.length > _maxMediaLength) {
      showSnackBar('Can not upload more than $_maxMediaLength media');
    }

  final filePaths = lst.sublist(0, min(_maxMediaLength, lst.length));

  // Always update local preview state so the picker shows selected items.
  state = state.copyWith(filePaths: filePaths.toSet());

    // Notify parent if it provided a callback.
    if (onChanged != null) {
      debugPrint('mediaPicker notify parent: files=${filePaths.length}');
      onChanged.call(filePaths.toSet());
    }
  }

  Future<void> _takePicture(ValueChanged<Set<String>>? onChanged) async {
    if (_isPicking || !_canPickMoreMedia()) return;
    _isPicking = true;
    final result = await ImagePicker().pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: _preferredCameraDevice,
    );
    _isPicking = false;

    if (result == null) return;

    final current = _maxMediaLength == 1 ? <String>{} : state.filePaths;
    final lst = [...current, result.path];
    final filePaths = lst.sublist(0, min(_maxMediaLength, lst.length));

    // Update local preview state first, then notify parent.
    state = state.copyWith(filePaths: filePaths.toSet());
    if (onChanged != null) {
      debugPrint('mediaPicker takePicture notify parent: files=${filePaths.length}');
      onChanged.call(filePaths.toSet());
    }
  }

  bool _canPickMoreMedia() {
    final current = state.filePaths;
    // Allow picking if under limit OR if maxLength is 1 (replacement mode)
    if (current.length < _maxMediaLength || _maxMediaLength == 1) return true;

    showSnackBar('Can not upload more than $_maxMediaLength media');
    return false;
  }

  void removeImage(String image, ValueChanged<Set<String>>? onChanged) {
    final set = {...state.filePaths};
    set.remove(image);
    state = state.copyWith(filePaths: set);
    debugPrint('mediaPicker removeImage: remaining=${set.length}');
    
    // Notify parent of the change
    if (onChanged != null) {
      debugPrint('mediaPicker removeImage notify parent: files=${set.length}');
      onChanged.call(set);
    }
  }

  void previewImage(BuildContext context, String image) =>
      navigateWithFade(context, PhotoPreviewPage(imageUrls: [image]));
}
