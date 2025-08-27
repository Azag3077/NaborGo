import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/ad.dart';

/// Handles taps on an ad based on its actionKind:
/// 0=None, 1=DeepLink (e.g., naborgo://...), 2=ExternalUrl (https://...),
/// 3=InAppRoute (Navigator.pushNamed).
Future<void> handleAdTap(final BuildContext context, final AdDto ad) async {
  final int kind = ad.actionKind;
  final String? value = ad.actionValue;

  if (kind == 0 || value == null || value.isEmpty) {
    return;
  }

  if (kind == 1) {
    final Uri uri = Uri.parse(value);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return;
  }

  if (kind == 2) {
    final Uri uri = Uri.parse(value);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return;
  }

  if (kind == 3) {
    if (!context.mounted) {
      return;
    }
    Navigator.of(context).pushNamed(value);
    return;
  }
}