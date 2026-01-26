import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/blocked_user.dart';
import '../data/network/api_response.dart';
import '../data/network/api_services/user.dart';
import '../utils/paginated_provider.dart';

final blockedUsersProvider =
    AsyncNotifierProvider.family<BlockedUsersNotifier, List<BlockedUser>, void>(
  BlockedUsersNotifier.new,
);

class BlockedUsersNotifier extends PaginatedNotifier<BlockedUser, void> {
  @override
  Future<PaginatedResponse<BlockedUser>> fetchData({
    required int pageNumber,
    required int pageSize,
  }) async {
    final response = await UserApiService.getBlockedUsers(
      page: pageNumber,
      pageSize: pageSize,
    );

    if (response.error != null) {
      throw response.error!.message;
    }

    return PaginatedResponse(
      data: response.data ?? [],
      totalCount: response.data?.length ?? 0,
    );
  }
}
