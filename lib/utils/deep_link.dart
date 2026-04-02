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

  String? postIdRaw;
  String? orderId;

  // Supports custom-scheme forms like myapp://item/:id and myapp://order/:id.
  if (uri.host == 'item' || uri.host == 'order') {
    final id = segments.first;
    if (uri.host == 'item') {
      postIdRaw = id;
    }
    if (uri.host == 'order') {
      orderId = id;
    }
  }

  // Supports app/universal links like https://<domain>/deeplinks/posts/:id
  // and https://<domain>/deeplinks/orders/:id where host is the web domain.
  if (postIdRaw == null &&
      orderId == null &&
      segments.length >= 3 &&
      segments[0] == 'deeplinks') {
    final type = segments[1];
    final id = segments[2];

    if (type == 'posts') {
      postIdRaw = id;
    }
    if (type == 'orders') {
      orderId = id;
    }
  }

  if (postIdRaw != null) {
    final postId = int.tryParse(postIdRaw);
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
  } else if (orderId != null) {
    pushNamed(
      ctx,
      OrderDetailsPageBuilder.routeName,
      arguments: OrderDetailsPageBuilderArgs(
        postId: orderId,
        isRegularOrder: true,
        // UNKNOWN AT THIS POINT
        isOwnedByCurrentUser: false,
        routedFrom: PostOrderDetailsRoutedFrom.notification,
      ),
    );
  }
}
