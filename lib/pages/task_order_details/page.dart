import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/feed.dart';
import '../../utils/providers.dart';
import 'owner/page.dart';
import 'viewer/page.dart';

class TaskOrderDetailPage extends ConsumerWidget {
  const TaskOrderDetailPage({super.key});

  static const routeName = 'task-order-details';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider);
    final details = ModalRoute.of(context)!.settings.arguments;

    if (details is UserFeed) return OwnerTaskOrderDetailPage(details.id, true);

    if (details is TaskDetails && details.userId == userProfile!.id) {
      return OwnerTaskOrderDetailPage(details.id, false);
    }

    return ViewerTaskOrderDetailPage(details as TaskDetails);
  }
}
