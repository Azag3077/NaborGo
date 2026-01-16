import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../data/network/constants.dart';

final unreadOrderChatCountProvider = NotifierProvider<
    UnreadOrderChatCountNotifier, Map<String, int>>(
  UnreadOrderChatCountNotifier.new,
);

class UnreadOrderChatCountNotifier
    extends Notifier<Map<String, int>> {
  static const _unseenOrderChatKey = 'unread_chat_counts';
  static const _storage = FlutterSecureStorage();

  @override
  Map<String, int> build() {
    loadFromStorage();
    return {};
  }

  /// Load chat counts from secure storage as a JSON map.
  Future<void> loadFromStorage() async {
    final userId = await _storage.read(key: userIdKey);
    if (userId == null) {
      state = <String, int>{};
      return;
    }
    final raw = await _storage.read(key: _unseenOrderChatKey + userId!);

    if (raw == null || raw.isEmpty) {
      state = <String, int>{};
      return;
    }

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    state = decoded.map((key, value) => MapEntry(key, value as int));
  }

  Future<void> _saveToStorage() async {
    final userId = await _storage.read(key: userIdKey);
    await _storage.write(key: _unseenOrderChatKey + userId!, value: jsonEncode(state));
  }

  Future<void> increment(String orderId) async {
    final updatedCount = (state[orderId] ?? 0) + 1;
    state = {...state, orderId: updatedCount};
    await _saveToStorage();
  }

  Future<void> reset(String orderId) async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final updated = {...state}..remove(orderId);
      state = updated;
      await _saveToStorage();
    });
  }

  Future<void> setCount(String orderId, int count) async {
    state = {...state, orderId: count};
    await _saveToStorage();
  }

  int getCount(String orderId) => state[orderId] ?? 0;

  Future<void> refreshFromStorage() => loadFromStorage();
}
