import 'dart:developer';

import 'package:url_launcher/url_launcher.dart';

void dialContact(String phoneNumber) async {
  final Uri phoneUri = Uri(
    scheme: 'tel',
    path: phoneNumber,
  );

  if (await canLaunchUrl(phoneUri)) {
    await launchUrl(phoneUri);
  } else {
    log('Could not launch $phoneUri');
  }
}
