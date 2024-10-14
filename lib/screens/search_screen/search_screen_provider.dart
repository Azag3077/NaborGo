import 'package:flutter_riverpod/flutter_riverpod.dart';

class _State {
  _State();

  _State copyWith() => _State();
}

class SearchScreenNotifier extends StateNotifier<_State> {
  SearchScreenNotifier() : super(_State());
}

final searchScreenNotifierProvider =
    StateNotifierProvider<SearchScreenNotifier, _State>(
        (_) => SearchScreenNotifier());
