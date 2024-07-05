import 'package:flutter/material.dart';

void pushTo(BuildContext context, Widget page) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => page),
  );
}

void pop<T>(BuildContext context, [T? result]) =>
    Navigator.of(context).pop(result);
