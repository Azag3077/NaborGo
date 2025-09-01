import '../core/navigation/route_observer.dart';
import '../main.dart';
import '../pages/post_and_regular_order_details/page.dart';
import '../routers/router.dart';

void handleDeepLink(Uri? uri) {
  if (uri == null || currentRouteName == '/') return;

  final ctx = navigatorKey.currentContext;
  if (ctx == null || !ctx.mounted) return;

  final segments = uri.pathSegments;
  if (segments.isEmpty) return;
  // 'posts' or 'orders'
  final id = segments[0]; // Could be int (post) or string (UUID for orders)

  if (uri.host == 'item') {
    final postId = int.tryParse(id);
    if (postId == null) return;

    pushNamed(
      ctx,
      OrderDetailsPageBuilder.routeName,
      arguments: OrderDetailsPageBuilderArgs(
        postId: postId,
        isRegularOrder: true,
        // UNKNOWN AT THIS POINT
        isOwnedByCurrentUser: true,
        // UNKNOWN AT THIS POINT
        isSharedPost: true,
        routedFrom: PostOrderDetailsRoutedFrom.notification,
      ),
    );
  } else if (uri.host == 'order') {
    pushNamed(
      ctx,
      OrderDetailsPageBuilder.routeName,
      arguments: OrderDetailsPageBuilderArgs(
        postId: id,
        isRegularOrder: true,
        isOwnedByCurrentUser: true,
        routedFrom: PostOrderDetailsRoutedFrom.notification,
      ),
    );
  }
}
