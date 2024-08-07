import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../edit_profile_provider.dart';

class VendorEditProfileScreen extends ConsumerWidget {
  const VendorEditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(customerEditProfileNotifierProvider);
    final notifier = ref.read(customerEditProfileNotifierProvider.notifier);

    return const Scaffold();
  }
}
