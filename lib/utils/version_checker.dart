import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../core/services/app_version.dart';
import '../data/models/app_version.dart';
import '../data/network/api_services/app_config.dart';
import '../pages/force_update/force_update_dialog.dart';
import '../pages/force_update/optional_update_dialog.dart';

/// Checks app version and shows update dialog if needed
/// 
/// Returns `true` if app can proceed, `false` if blocked by force update
Future<bool> checkAppVersion(BuildContext context) async {
  try {
    // Get current app version
    final appInfo = await AppInfo.get();
    final platform = Platform.isIOS ? 'iOS' : 'Android';
    
    // Check version with backend
    final response = await AppConfigService.checkVersion(
      currentVersion: appInfo.version,
      platform: platform,
    );
    
    // Handle API error - allow app to proceed (fail open)
    if (response.hasError || response.data == null) {
      debugPrint('Version check failed: ${response.error?.message ?? "Unknown error"}');
      return true; // Allow usage if version check fails
    }
    
    final status = response.data!;
    
    // No update needed
    if (!status.needsUpdate) {
      return true;
    }
    
    // Show appropriate dialog based on update requirement
    if (!context.mounted) return true;
    
    if (status.isForceUpdate) {
      // Force update - show blocking dialog
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => ForceUpdateDialog(status: status),
      );
      // Keep dialog open - user must update
      return false;
    } else if (status.isOptionalUpdate) {
      // Optional update - show dismissible dialog
      await showDialog(
        context: context,
        barrierDismissible: true,
        builder: (_) => OptionalUpdateDialog(status: status),
      );
      // Allow app to proceed
      return true;
    }
    
    return true;
  } catch (e) {
    // Fail open - allow app usage if version check crashes
    debugPrint('Version check error: $e');
    return true;
  }
}
