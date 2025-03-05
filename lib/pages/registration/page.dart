import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import 'customer/page.dart';
import 'vendor/page.dart';

class RegPageArgs {
  const RegPageArgs({
    required this.role,
    required this.authType,
    this.phoneNumber,
    this.email,
    this.token,
    this.firstname,
    this.lastname,
  });

  final Role role;
  final AuthType authType;
  final String? phoneNumber;
  final String? email;
  final String? token;
  final String? firstname;
  final String? lastname;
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
          return CustomerRegistrationScreen(
            role: args.role,
            authType: args.authType,
            phoneNumber: args.phoneNumber,
            email: args.email,
            token: args.token,
            firstname: args.firstname,
            lastname: args.lastname,
          );
        }

        return VendorRegistrationScreen(
          role: args.role,
          authType: args.authType,
          phoneNumber: args.phoneNumber,
          email: args.email,
          token: args.token,
        );
      },
    );
  }
}
