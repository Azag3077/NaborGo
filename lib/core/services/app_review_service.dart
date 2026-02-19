import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:in_app_review/in_app_review.dart';

import '../../data/models/user.dart';

class AppReviewService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static final InAppReview _inAppReview = InAppReview.instance;

  static const String _openCountPrefix = 'app_review_open_count_';
  static const String _lastPromptPrefix = 'app_review_last_prompt_';
  static const String _promptCountPrefix = 'app_review_prompt_count_';

  static const int _minimumOpensBeforePrompt = 6;
  static const int _cooldownDays = 30;
  static const int _maxPromptsPerUser = 3;
  static const double _promptProbability = 0.3;

  static bool _sessionChecked = false;

  static Future<void> maybePrompt(UserProfile user) async {
    if (_sessionChecked) return;
    _sessionChecked = true;

    if (user.isGuest) return;
    if (user.roleNames.isEmpty || !user.roleNames.first.isCurrentUserCustomer) {
      return;
    }

    final userId = user.id;
    final openCount = await _incrementOpenCount(userId);
    if (openCount < _minimumOpensBeforePrompt) return;

    final promptCount =
        await _readInt(key: '$_promptCountPrefix$userId', fallback: 0);
    if (promptCount >= _maxPromptsPerUser) return;

    final lastPromptAt = await _readDate('$_lastPromptPrefix$userId');
    if (lastPromptAt != null &&
        DateTime.now().difference(lastPromptAt).inDays < _cooldownDays) {
      return;
    }

    final canRequestReview = await _inAppReview.isAvailable();
    if (!canRequestReview) return;

    final shouldPrompt = Random().nextDouble() < _promptProbability;
    if (!shouldPrompt) return;

    await _inAppReview.requestReview();

    await _storage.write(
      key: '$_lastPromptPrefix$userId',
      value: DateTime.now().toIso8601String(),
    );
    await _storage.write(
      key: '$_promptCountPrefix$userId',
      value: (promptCount + 1).toString(),
    );
  }

  static Future<int> _incrementOpenCount(String userId) async {
    final key = '$_openCountPrefix$userId';
    final current = await _readInt(key: key, fallback: 0);
    final updated = current + 1;
    await _storage.write(key: key, value: updated.toString());
    return updated;
  }

  static Future<int> _readInt({
    required String key,
    required int fallback,
  }) async {
    final raw = await _storage.read(key: key);
    return int.tryParse(raw ?? '') ?? fallback;
  }

  static Future<DateTime?> _readDate(String key) async {
    final raw = await _storage.read(key: key);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }
}
