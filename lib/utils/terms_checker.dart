import 'package:flutter/material.dart';

import '../data/enums.dart';
import '../data/models/user.dart';
import '../data/network/api_services/terms.dart';
import '../pages/terms_acceptance/terms_acceptance_screen.dart';

/// Checks if user needs to accept updated terms before critical actions
/// Returns true if user can proceed, false if blocked
Future<bool> checkTermsBeforeCriticalAction(
  BuildContext context, {
  required Role userRole,
}) async {
  // Get terms status based on user role
  final response = userRole.isVendor
      ? await TermsController.getVendorTermsStatus()
      : await TermsController.getCustomerTermsStatus();

  if (response.hasError) {
    // If we can't check terms, allow to proceed (fail open)
    debugPrint('Failed to check terms status: ${response.error?.message}');
    return true;
  }

  final termsStatus = response.data!;

  // If no update required, allow to proceed
  if (!termsStatus.requiresUpdate) {
    return true;
  }

  // Show terms acceptance screen
  if (!context.mounted) return false;

  final accepted = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (_) => TermsAcceptanceScreen(
        termsStatus: termsStatus,
        userRole: userRole,
      ),
    ),
  );

  // Return true if accepted, false otherwise
  return accepted ?? false;
}
