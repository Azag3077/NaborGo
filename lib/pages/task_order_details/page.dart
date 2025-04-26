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
    final details = ModalRoute.of(context)!.settings.arguments as TaskDetails;
    final isUserTask = details.userId == userProfile!.id;

    if (isUserTask) return OwnerTaskOrderDetailPage(details);

    return ViewerTaskOrderDetailPage(details);
  }
}
