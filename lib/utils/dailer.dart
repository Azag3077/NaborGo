import 'package:url_launcher/url_launcher.dart';

void dialContact(String phoneNumber) async {
  print(phoneNumber);
  final Uri phoneUri = Uri(
    scheme: 'tel',
    path: phoneNumber,
  );

  if (await canLaunchUrl(phoneUri)) {
    await launchUrl(phoneUri);
  } else {
    throw 'Could not launch $phoneUri';
  }
}
