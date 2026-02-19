import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:in_app_review/in_app_review.dart';

class AppReviewService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static final InAppReview _inAppReview = InAppReview.instance;

  static const String _completedCountPrefix = 'app_review_completed_count_';
  static const String _completedOrderPrefix = 'app_review_completed_order_';
  static const String _lastPromptPrefix = 'app_review_last_prompt_';
  static const String _promptCountPrefix = 'app_review_prompt_count_';

  static const int _minimumCompletedBeforePrompt = 2;
  static const int _completedPromptInterval = 3;
  static const int _cooldownDays = 45;
  static const int _maxPromptsPerUser = 3;
  static const double _promptProbability = 0.3;

  static Future<void> markCompletedOrderAndMaybePrompt({
    required String userId,
    required String orderId,
    required bool isCurrentUserCustomer,
  }) async {
    if (!isCurrentUserCustomer) return;
    if (userId.isEmpty || userId == 'guestUser') return;

    final processedOrderKey = '$_completedOrderPrefix${userId}_$orderId';
    final alreadyProcessed =
        await _storage.read(key: processedOrderKey) == 'true';
    if (alreadyProcessed) return;

    await _storage.write(key: processedOrderKey, value: 'true');

    final completedCount = await _incrementCompletedCount(userId);
    final isMilestone = completedCount >= _minimumCompletedBeforePrompt &&
        (completedCount - _minimumCompletedBeforePrompt) %
                _completedPromptInterval ==
            0;
    if (!isMilestone) return;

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

  static Future<int> _incrementCompletedCount(String userId) async {
    final key = '$_completedCountPrefix$userId';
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
