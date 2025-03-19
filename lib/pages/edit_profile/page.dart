import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../utils/providers.dart';
import 'customer/page.dart';
import 'vendor/page.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  static const routeName = 'edit-profile';

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        final role = ref.read(userProfileProvider)!.roleNames.first;

        if (role == Role.customer) {
          return const CustomerEditProfileScreen();
        }
        return const VendorEditProfileScreen();
      },
    );
  }
}
