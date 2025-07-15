import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../screens/image_viewer/provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UnreadOrderChatCountNotifier extends StateNotifier<Map<String, int>> {
  static const _unseenOrderChatKey = 'unread_chat_counts';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  UnreadOrderChatCountNotifier() : super({}) {
    loadFromStorage();
  }

  /// Load chat counts from secure storage as a JSON map.
  Future<void> loadFromStorage() async {
    final raw = await _storage.read(key: _unseenOrderChatKey);

    if (raw == null || raw.isEmpty) {
      state = <String, int>{};
      return;
    }

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    state = decoded.map((key, value) => MapEntry(key, value as int));
  }

  Future<void> _saveToStorage() async {
    await _storage.write(key: _unseenOrderChatKey, value: jsonEncode(state));
  }

  Future<void> increment(String orderId) async {
    final updatedCount = (state[orderId] ?? 0) + 1;
    state = {...state, orderId: updatedCount};
    await _saveToStorage();
  }

  Future<void> reset(String orderId) async {
    // WidgetsBinding.instance.addPostFrameCallback((_) async {
      final updated = {...state}..remove(orderId);
      state = updated;
      await _saveToStorage();
    // });
  }

  Future<void> setCount(String orderId, int count) async {
    state = {...state, orderId: count};
    await _saveToStorage();
  }

  int getCount(String orderId) => state[orderId] ?? 0;

  Future<void> refreshFromStorage() => loadFromStorage();
}

final unreadOrderChatCountProvider =
    StateNotifierProvider<UnreadOrderChatCountNotifier, Map<String, int>>(
  (ref) => UnreadOrderChatCountNotifier(),
);