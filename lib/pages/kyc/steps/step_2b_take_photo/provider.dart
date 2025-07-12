import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final kycStep2bTakePhotoPageProvider = Provider((_) => _Provider());

class _Provider {
  RRect? _cutoutRRect;

  void onHoleCalculated(RRect rRect) => _cutoutRRect = rRect;

  Rect? onCutoutRect() => _cutoutRRect?.outerRect;
}
