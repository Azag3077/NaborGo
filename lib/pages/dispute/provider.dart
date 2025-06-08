// import 'dart:async';
//
// import 'package:dio/dio.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../data/network/api_response.dart';
// import '../../data/network/api_services/dispute.dart';
// import '../../providers/pagination_backup.dart';
//
// final disputePageFutureProvider = AsyncNotifierProviderFamily<
//     _AsyncNotifier,
//     PaginatedResponseWithExtra<DisputeMessage, DisputeResponse>,
// // PaginatedResponse<DisputeMessage>,
//     (String, bool)>(_AsyncNotifier.new);
//
// class _AsyncNotifier extends PaginatedFamilyAsyncNotifier<DisputeMessage,
//     DisputeResponse, (String, bool)> {
//   final _pageSize = 20;
//
//   @override
//   Future<PaginatedResponseWithExtra<DisputeMessage, DisputeResponse>>
//       // Future<PaginatedResponse<DisputeMessage>>
//       fetchData({
//     required int page,
//     required String search,
//     required CancelToken cancelToken,
//   }) async {
//     final (orderId, isRegularOrder) = arg;
//     return await DisputeController.getDisputeDataOld(
//       id: orderId,
//       // searchTerm: searchTerm,
//       pageNumber: page,
//       pageSize: _pageSize,
//     );
//   }
// }
