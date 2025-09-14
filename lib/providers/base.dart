import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class BaseAsyncNotifier<State> extends AsyncNotifier<State> {
  DateTime? _lastFetch;
  bool _shouldRebuildOnResume = false;

  Duration get refreshInterval => const Duration(minutes: 10);

  @override
  FutureOr<State> build() async {
    ref.onResume(_onResume);
    ref.onCancel(_onCancel);
    return _build();
  }

  FutureOr<State> buildState();

  Future<State> _build() async {
    final result = await buildState();
    _lastFetch = DateTime.now();
    return result;
  }

  Future<void> _onResume() async {
    if (state.valueOrNull == null || state.hasError) {
      _shouldRebuildOnResume = true;

      WidgetsBinding.instance
          .addPostFrameCallback((_) => state = AsyncLoading());
    }

    if (!state.hasValue || _lastFetch == null) return;

    final elapsed = DateTime.now().difference(_lastFetch!);
    final expired = elapsed >= refreshInterval;

    if (expired || _shouldRebuildOnResume) {
      _shouldRebuildOnResume = false;
      state = await AsyncValue.guard(_build);
    }
  }

  void _onCancel() {
    if (state.hasError || _shouldRebuildOnResume || state.valueOrNull == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        state = AsyncLoading();
      });
    }
  }

  void invalidate() {
    _shouldRebuildOnResume = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      state = AsyncLoading();
    });
  }
}

abstract class BaseFamilyAsyncNotifier<State, Arg>
    extends FamilyAsyncNotifier<State, Arg> {
  DateTime? _lastFetch;
  bool _shouldRebuildOnResume = false;

  Duration get refreshInterval => const Duration(minutes: 10);

  @override
  FutureOr<State> build(Arg arg) async {
    ref.onResume(_onResume);
    ref.onCancel(_onCancel);
    return _build();
  }

  FutureOr<State> buildState(Arg arg);

  Future<State> _build() async {
    final result = await buildState(arg);
    _lastFetch = DateTime.now();
    return result;
  }

  Future<void> _onResume() async {
    if (state.valueOrNull == null || state.hasError) {
      _shouldRebuildOnResume = true;

      WidgetsBinding.instance
          .addPostFrameCallback((_) => state = AsyncLoading());
    }

    if (!state.hasValue || _lastFetch == null) return;

    final elapsed = DateTime.now().difference(_lastFetch!);
    final expired = elapsed >= refreshInterval;

    if (expired || _shouldRebuildOnResume) {
      _shouldRebuildOnResume = false;
      state = await AsyncValue.guard(_build);
    }
  }

  void _onCancel() {
    if (!_shouldRebuildOnResume) return;

    WidgetsBinding.instance
        .addPostFrameCallback((_) => state = const AsyncLoading());
  }

  void invalidate() => _shouldRebuildOnResume = true;
}
