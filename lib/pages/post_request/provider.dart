import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final postRequestPageProvider = Provider((_) => _Provider());
// final postRequestPageProvider1 = NotifierProvider((_) => _Provider());

class _Provider {
  String _description1 = '';
  String _description2 = '';
  String _location = '';
  String _contact = '';

  void updateDescription1(String value) => _description1 = value;

  void updateDescription2(String value) => _description2 = value;

  void updateLocation(String value) => _location = value;

  void updateContact(String value) => _contact = value;

  void onPostRequest(BuildContext context, GlobalKey<FormState> formKey) {
    if (!formKey.currentState!.validate()) return;
  }
}
