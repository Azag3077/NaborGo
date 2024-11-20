import 'dart:ui';

import 'package:flutter/cupertino.dart';

class Service {
  final int id;
  final String name;
  final String description;
  final String iconUrl;
  final Color iconBgColor;

  Service({
    required this.id,
    required this.name,
    required this.description,
    required this.iconUrl,
    required this.iconBgColor,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      iconUrl: json['iconUrl'],
      iconBgColor: Color(int.parse(json['iconBackgroundColorHex'])),
    );
  }
}

class ServicesModel {
  const ServicesModel({
    this.totalCount = 0,
    this.services = const [],
  });

  final int totalCount;
  final List<Service> services;

  factory ServicesModel.fromJson(Map<String, dynamic> json) {
    return ServicesModel(
      totalCount: json['totalCount'],
      services:
          json['data'].map<Service>((json) => Service.fromJson(json)).toList(),
    );
  }
}
