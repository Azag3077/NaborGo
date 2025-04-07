import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../components/spinner.dart';
import '../../data/network/api_services/post.dart';
import '../../routers/router.dart';
import '../../utils/toast.dart';
import '../help_feed/provider.dart';

final postRequestPageProvider1 =
    NotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.title = '',
    this.description = '',
    this.location = '',
    this.contact = '',
    this.isUrgent = false,
    this.filePaths = const [],
  });

  final String title;
  final String description;
  final String location;
  final String contact;
  final bool isUrgent;
  final List<String> filePaths;

  _State copyWith({
    String? title,
    String? description,
    String? location,
    String? contact,
    bool? isUrgent,
    List<String>? filePaths,
  }) {
    return _State(
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      contact: contact ?? this.contact,
      isUrgent: isUrgent ?? this.isUrgent,
      filePaths: filePaths ?? this.filePaths,
    );
  }
}

class _Notifier extends Notifier<_State> {
  @override
  _State build() => const _State();

  void updateTitle(String value) => state = state.copyWith(title: value);

  void updateDescription(String value) =>
      state = state.copyWith(description: value);

  void updateLocation(String value) => state = state.copyWith(location: value);

  void toggleIsUrgent() => state = state.copyWith(isUrgent: !state.isUrgent);

  Future<void> openFilePicker() async {
    final result = await ImagePicker().pickMultiImage();

    state = state.copyWith(filePaths: result.map((e) => e.path).toList());
  }

  void updateContact(String value) => state = state.copyWith(contact: value);

  Future<void> onPostRequest(
    BuildContext context,
    GlobalKey<FormState> formKey,
  ) async {
    if (!formKey.currentState!.validate()) return;

    showSpinnerDialog(context, canPop: true);

    final latlng = _getLatLngFromAddress(state.location);

    final result = await PostsController.postFeed(
      title: state.title,
      content: state.description,
      isUrgent: state.isUrgent,
      latitude: latlng.first,
      longitude: latlng.last,
      contact: state.contact,
      filePaths: state.filePaths,
    );

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    ref.read(helpFeedPageProvider.notifier).onRefresh();
  }
}

List<double> _getLatLngFromAddress(String address) => [0, 0];
