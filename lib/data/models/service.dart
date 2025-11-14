import 'dart:ui';

import 'package:flutter/cupertino.dart';

class Service {
  final int id;
  final String name;
  final String agentNoun;
  final String description;
  final String iconUrl;
  final Color iconBgColor;

  Service({
    required this.id,
    required this.name,
    required this.agentNoun,
    required this.description,
    required this.iconUrl,
    required this.iconBgColor,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'],
      agentNoun: json['agentNoun'] ?? json['name'],
      description: json['description'] ?? '',
      iconUrl: json['iconUrl'] ?? '',
      iconBgColor: Color(int.tryParse(json['iconBackgroundColorHex'] ?? '')  ?? 0xff5fffff)
    );
  }
}

class ServicesData {
  const ServicesData({
    this.totalCount = 0,
    this.services = const [],
  });

  final int totalCount;
  final List<Service> services;

  factory ServicesData.fromJson(Map<String, dynamic> json) {
    return ServicesData(
      totalCount: json['totalCount'],
      services:
          json['data'].map<Service>((json) => Service.fromJson(json)).toList(),
    );
  }
}
