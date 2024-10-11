import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api_services/models/user.dart';
import 'screens/customer.dart';
import 'screens/vendor.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        final role = ModalRoute.of(context)!.settings.arguments as Role;

        if (role == Role.customer) {
          return const CustomerRegistrationScreen();
        }
        return const VendorRegistrationScreen();
      },
    );
  }
}
