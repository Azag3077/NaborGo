import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../data/network/api_services/services.dart';
import '../../routers/router.dart';
import '../../utils/snack_bar.dart';

final rateVendorPageProvider =
    AutoDisposeNotifierProvider<_Notifier, (int, bool)>(_Notifier.new);

class _Notifier extends AutoDisposeNotifier<(int rating, bool showError)> {
  String _text = '';

  @override
  (int, bool) build() => (0, false);

  Future<void> updateState(BuildContext context, int value) async {
    final (currentRating, _) = state;
    // If clicking the same rating, uncheck it
    if (currentRating == value) {
      state = (0, false);
    } else {
      state = (value, false); // Clear error when rating is selected
      
      // Show message for ratings 3 or lower
      if (value <= 3) {
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.sentiment_dissatisfied_rounded, color: Colors.orange.shade700),
                const SizedBox(width: 8),
                const Text('We\'re Sorry'),
              ],
            ),
            content: const Text(
              'We apologize for your experience. This vendor will not be suggested to you in the future.',
              style: TextStyle(height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  void onReviewChanged(String text) => _text = text;

  Future<void> onDone(
      BuildContext context, GlobalKey<FormState> formKey) async {
    if (!formKey.currentState!.validate()) return;

    final (rating, _) = state;

    // Ensure a rating has been selected
    if (rating == 0) {
      state = (0, true); // Show validation error
      return;
    }

    final arg = ModalRoute.of(context)!.settings.arguments;
    final (id, isRegularOrder) = arg as (String, bool);

    showSpinnerDialog(context);
    final result = await ServicesController.reviewVendor(
      id: id,
      comment: _text,
      rating: rating,
      isRegularOrder: isRegularOrder,
    );

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    pop(context, true);
  }
}
