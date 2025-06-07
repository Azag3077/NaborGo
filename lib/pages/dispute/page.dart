import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'provider.dart';

class DisputePage extends ConsumerWidget {
  const DisputePage(this.args, {super.key});

  final (String, bool) args;
  static const routeName = 'dispute';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(disputePageFutureProvider(args));
    final notifier = ref.watch(disputePageFutureProvider(args).notifier);

    final a = asyncValue.value!;
    print(a.extra);
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () => ref.refresh(disputePageFutureProvider(args)),
          child: Text('Retry'),
        ),
      ),
    );
  }
}
