import 'package:flutter_riverpod/flutter_riverpod.dart';

enum LoadableButton {
  accept,
  cancel,
  confirmInProgress,
  serviceNotStarted,
}

class OrderDetailsRequest {
  final String id;
  final bool isPost;

  const OrderDetailsRequest({required this.id, required this.isPost});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderDetailsRequest &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          isPost == other.isPost;

  @override
  int get hashCode => id.hashCode ^ isPost.hashCode;
}

final loadingStateProvider =
    StateProvider.family<Set<LoadableButton>, String>((_, __) => {});
