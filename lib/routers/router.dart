import 'package:flutter/material.dart';

Future<T?> pushNamed<T extends Object?>(
  BuildContext context,
  String routeName, {
  Object? arguments,
}) async =>
    await Navigator.of(context).pushNamed<T>(routeName, arguments: arguments);

Future<void> pushReplacementNamed(
  BuildContext context,
  String routeName, {
  Object? arguments,
}) async =>
    await Navigator.pushReplacementNamed(context, routeName,
        arguments: arguments);

void pushNamedAndRemoveUntil(
  BuildContext context,
  String routeName, {
  String until = '/',
  Object? arguments,
}) =>
    Navigator.pushNamedAndRemoveUntil(
      context,
      routeName,
      (route) => route.settings.name == until,
      arguments: arguments,
    );

void popUntil(BuildContext context, [String routeName = '/']) {
  Navigator.popUntil(context, (route) => route.settings.name == routeName);

  if (!Navigator.canPop(context)) {
    Navigator.pushNamedAndRemoveUntil(context, routeName, (route) => false);
  }
}

void pop<T extends Object?>(BuildContext context, [T? result]) =>
    Navigator.of(context).pop<T>(result);

void navigateWithFade(BuildContext context, Widget page) {
  Navigator.of(context).push(
    PageRouteBuilder(
      opaque: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 500),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

// void _onMediaTap(BuildContext context, int index) {
//   Navigator.of(context).push(
//     PageRouteBuilder(
//       opaque: false,
//       barrierColor: Colors.transparent,
//       pageBuilder: (context, animation, secondaryAnimation) {
//         return PhotoPreviewPage(
//           imageUrls: imageUrls,
//           initialIndex: index,
//         );
//       },
//       transitionDuration: const Duration(milliseconds: 500),
//       reverseTransitionDuration: const Duration(milliseconds: 300),
//       transitionsBuilder: (context, animation, secondaryAnimation, child) {
//         return FadeTransition(opacity: animation, child: child);
//       },
//     ),
//   );
// }
