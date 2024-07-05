import 'package:flutter/material.dart';

void pushTo(BuildContext context, Widget page) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => page),
  );
}

void pushReplacement(BuildContext context, Widget page) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => page),
  );
}

Future<Object?> pushAndRemoveUntil(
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

void pop<T>(BuildContext context, [T? result]) =>
    Navigator.of(context).pop(result);
