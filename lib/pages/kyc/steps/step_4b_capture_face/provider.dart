import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final kycStep4bTakeCaptureFacePageProvider = Provider((_) => _Provider());

class _Provider {
  Rect? _cutoutRRect;

  void onHoleCalculated(Rect rect) => _cutoutRRect = rect.inflate(80);

  Rect? onCutoutRect() => _cutoutRRect;
}
