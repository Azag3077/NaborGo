import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import 'customer/screen.dart';
import 'vendor/screen.dart';

class RegPageArgs {
  const RegPageArgs({
    required this.role,
    required this.regWithEmail,
  });

  final Role role;
  final bool regWithEmail;
}

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  static const routeName = 'registration';

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        final args = ModalRoute.of(context)!.settings.arguments as RegPageArgs;

        if (args.role == Role.customer) {
          return const CustomerRegistrationScreen();
        }
        return const VendorRegistrationScreen();
      },
    );
  }
}
