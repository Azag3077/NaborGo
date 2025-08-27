// data/models/ad_dto.dart
import 'package:flutter/foundation.dart';

@immutable
class AdDto {
  final int id;
  final String title;
  final String? subtitle;
  final String? caption;
  final String imageUri;

  /// 0=None, 1=DeepLink, 2=ExternalUrl, 3=InAppRoute
  final int actionKind;

  final String? actionValue;

  /// Example mapping (adjust numbers to your backend if different):
  /// 1=HomeSwiper, 2=HomeInlineCard, 3=CategoryStrip
  final int placement;

  /// Example mapping (adjust if different): 1=Banner, 2=CarouselCard
  final int renderKind;

  /// Optional card background color (e.g., "#0E6FFF")
  final String? backgroundColor;

  final int sortOrder;
  final bool showLogo;

  const AdDto({
    required this.id,
    required this.title,
    this.subtitle,
    this.caption,
    required this.imageUri,
    required this.actionKind,
    this.actionValue,
    required this.placement,
    required this.renderKind,
    this.backgroundColor,
    required this.sortOrder,
    required this.showLogo,
  });

  factory AdDto.fromJson(final Map<String, dynamic> json) {
    final dynamic rawId = json['id'];
    final int parsedId = rawId is int ? rawId : int.parse(rawId.toString());

    return AdDto(
      id: parsedId,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String?,
      caption: json['caption'] as String?,
      imageUri: json['imageUri'] as String,

      // Accept "InAppRoute" or 3, etc.
      actionKind: _parseEnum(json['actionKind'], _actionKindMap, 0),

      actionValue: json['actionValue'] as String?,

      // Accept "HomeSwiper" or 1
      placement: _parseEnum(json['placement'], _placementMap, 1),

      // Accept "CarouselCard" or 2
      renderKind: _parseEnum(json['renderKind'], _renderKindMap, 2),

      backgroundColor: json['backgroundColor'] as String?,
      sortOrder: json['sortOrder'] as int,
      showLogo: (json['showLogo'] as bool?) ?? true,
    );
  }

  /// Maps enum name -> int code. Adjust codes to match your backend.
  static const Map<String, int> _actionKindMap = <String, int>{
    'None': 0,
    'DeepLink': 1,
    'ExternalUrl': 2,
    'InAppRoute': 3,
  };

  static const Map<String, int> _placementMap = <String, int>{
    'HomeSwiper': 1,
    'HomeInlineCard': 2,
    'CategoryStrip': 3,
  };

  static const Map<String, int> _renderKindMap = <String, int>{
    'Banner': 1,
    'CarouselCard': 2,
  };

  static int _parseEnum(
    final dynamic raw,
    final Map<String, int> nameToCode,
    final int defaultValue,
  ) {
    if (raw == null) return defaultValue;

    if (raw is int) return raw;

    if (raw is String) {
      // Try name match first
      final int? byName = nameToCode[raw];
      if (byName != null) return byName;

      // Try numeric string
      final int? asInt = int.tryParse(raw);
      if (asInt != null) return asInt;
    }

    return defaultValue;
  }
}
