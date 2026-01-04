import 'dart:ui';

import 'package:flutter/cupertino.dart';

class Service {
  final int id;
  final String name;
  final String agentNoun;
  final String agentNounPlural;
  final String description;
  final String iconUrl;
  final Color iconBgColor;
  final bool? isLikelyFixedPricing;
  final bool? needsPhysicalInspection;

  Service({
    required this.id,
    required this.name,
    required this.agentNoun,
    required this.agentNounPlural,
    required this.description,
    required this.iconUrl,
    required this.iconBgColor,
    this.isLikelyFixedPricing,
    this.needsPhysicalInspection,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'],
      agentNoun: json['agentNoun'] ?? json['name'],
      agentNounPlural: json['agentNounPlural'] ?? json['agentNoun'] ?? '${json['name']}s',
      description: json['description'] ?? '',
      iconUrl: json['iconUrl'] ?? '',
      iconBgColor: Color(int.tryParse(json['iconBackgroundColorHex'] ?? '')  ?? 0xFFE8F5FF),
      isLikelyFixedPricing: json['isLikelyFixedPricing'],
      needsPhysicalInspection: json['needsPhysicalInspection'],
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
