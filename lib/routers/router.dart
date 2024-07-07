import 'package:flutter/material.dart';

Future<T?> pushNamed<T extends Object?>(
  BuildContext context,
  String routeName, {
  Object? arguments,
}) async =>
    await Navigator.of(context).pushNamed<T>(routeName, arguments: arguments);

Future<void> pushReplacementNamed(
    BuildContext context, String routeName) async {
  await Navigator.pushReplacementNamed(context, routeName);
}

Future<Object?> pushAndRemoveUntilA(
  BuildContext context,
  Widget page, [
  Route? route,
]) async {
  return await Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(
      builder: (_) => page,
    ),
    (r) {
      if (route == null) {
        return false;
      }
      return r == route;
    },
  );
}

void pushNamedAndRemoveUntil(BuildContext context, [String routeName = '/']) =>
    Navigator.pushNamedAndRemoveUntil(
        context, routeName, (route) => route.settings.name == routeName);

void popUntil(BuildContext context, [String routeName = '/']) {
  Navigator.popUntil(context, (route) => route.settings.name == routeName);

  if (!Navigator.canPop(context)) {
    Navigator.pushNamedAndRemoveUntil(context, routeName, (route) => false);
  }
}

void pop<T extends Object?>(BuildContext context, [T? result]) =>
    Navigator.of(context).pop<T>(result);
