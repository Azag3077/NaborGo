import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/network_error_widget.dart';
import '../../components/scrollview.dart';
import 'components/tile.dart';
import 'provider.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(walletPageProvider);
    final notifier = ref.watch(walletPageProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      backgroundColor: Colors.white,
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) {
          return NetworkErrorWidget(
            error: error,
            stackTrace: stackTrace,
            actionCallback: () => ref.refresh(walletPageProvider),
          );
        },
        data: (data) {
          return PaginatedScrollView(
            totalCount: data.totalCount,
            onFetch: notifier.onFetch,
            onRefresh: notifier.onRefresh,
            data: data.data,
            padding: EdgeInsets.zero,
            itemBuilder: (BuildContext context, int index) {
              final txn = data.data.elementAt(index);

              return TransactionTile(
                onTap: () => notifier.onTnx(context, txn),
                name: txn.uniqueReference.split('-').last,
                subText: 'Job done.',
                amount: txn.amount,
                isIncome: txn.isCredit,
              );
            },
          );
        },
      ),
    );
  }
}
