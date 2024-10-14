import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api_services/models/user.dart';
import '../../utils/providers.dart';
import 'screens/customer_edit_profile_screen.dart';
import 'screens/vendor_edit_profile_screen.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        final role = ref
            .read(userProfileProvider)!
            .roleNames
            .first;

        if (role == Role.customer) {
          return const CustomerEditProfileScreen();
        }
        return const VendorEditProfileScreen();
      },
    );
  }
}
