import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/network/api_response.dart';
import '../../../providers/pagination.dart';
import '../../data/models/wallet.dart';
import '../../data/network/api_services/wallets.dart';

final walletPageProvider =
    AsyncNotifierProvider<_Notifier, PaginatedResponse<TransactionItem>>(
        _Notifier.new);

class _Notifier extends PaginatedAsyncNotifier<TransactionItem> {
  final _sizePerPage = 20;

  @override
  Future<PaginatedResponse<TransactionItem>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    return await WalletsService.getWallets(
      pageNumber: page,
      searchTerm: search,
      pageSize: _sizePerPage,
    );
  }

  void onTnx(BuildContext context, TransactionItem txn) {}
}
