import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../data/network/api_services/feed.dart';

final offerHelpPageProvider = Provider((_) => _Provider());

class _Provider {
  String _description1 = '';
  String _description2 = '';
  String _location = '';
  String _price = '';

  void updateDescription2(String value) => _description2 = value;

  void updateLocation(String value) => _location = value;

  void updatePrice(String value) => _price = value;

  Future<void> onPostRequest(
    BuildContext context,
    GlobalKey<FormState> formKey,
  ) async {
    if (!formKey.currentState!.validate()) return;

    showSpinnerDialog(context, canPop: true);
    // final result = await PostsController.postFeed(
    //   title: 'title',
    //   content: 'content',
    //   isUrgent: 'isUrgent',
    //   latitude: 'latitude',
    //   longitude: 'longitude',
    // );
  }
}
