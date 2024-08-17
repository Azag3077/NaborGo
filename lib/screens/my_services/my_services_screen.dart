import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'my_services_provider.dart';

class MyServicesScreen extends ConsumerWidget {
  const MyServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myServicesNotifierProvider);
    final notifier = ref.read(myServicesNotifierProvider.notifier);

    return const Scaffold();
  }
}
