import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../utils/providers.dart';
import 'customer/page.dart';
import 'vendor/page.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const routeName = 'profile';

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        final role = ref.read(userProfileProvider)!.roleNames.first;

        if (role == Role.customer) {
          return const CustomerProfileScreen();
        }
        return const VendorProfileScreen();
      },
    );
  }
}
