import 'dart:developer';
import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

import 'snack_bar.dart';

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

void openAddressOnMap(String address) async {
  final mapUrl = Platform.isAndroid
      ? 'https://www.google.com/maps/dir/?api=1&destination='
      : 'https://maps.apple.com/?daddr=';

  final encodedAddress = Uri.encodeComponent(address);
  final mapUri = Uri.parse('$mapUrl$encodedAddress');

  try {
    await launchUrl(mapUri);
  } catch (e) {
    showSnackBar('Could not launch map');
  }
}
