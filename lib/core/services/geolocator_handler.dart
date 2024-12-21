import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';

import '../../../components/buttons.dart';
import '../../../main.dart';
import '../../../routers/router.dart';

class GeolocatorHandler with WidgetsBindingObserver {
  static final _instance = GeolocatorHandler._();

  factory GeolocatorHandler() => _instance;

  static Position? _position;

  static final _positionStream = Geolocator.getPositionStream(
    locationSettings: const LocationSettings(distanceFilter: 100),
  );

  // static const _locationSettings = LocationSettings(distanceFilter: 100);

  GeolocatorHandler._();

  Completer<void>? _resumeCompleter;

  /// Lifecycle event handler to detect when the app is resumed
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _resumeCompleter != null) {
      _resumeCompleter?.complete();
      _resumeCompleter = null;
    }
  }

  /// Stream user position if permission is granted
  static Stream<Position?> getPositionStream([bool canRecall = true]) async* {
    /// Check the location permission status.
    LocationPermission permission = await Geolocator.checkPermission();
    debugPrint('[Permission Check Result]: $permission');

    /// Permission not granted yet, request for it.
    if (permission == LocationPermission.denied) {
      await Future.delayed(const Duration(seconds: 1));
      permission = await Geolocator.requestPermission();
      debugPrint('[Permission Request Result]: $permission');
    }

    /// Permission has been previously requested but denied forever.
    if (permission == LocationPermission.deniedForever) {
      final context = navigatorKey.currentContext;
      if (context != null && context.mounted) {
        /// Show a dialog that asks the user if they would
        /// now like to grant the app this permission.
        final userDecision = await _showPermissionDialog(context);
        if (userDecision == true) {
          /// Start monitoring lifecycle changes
          _instance._resumeCompleter = Completer<void>();
          WidgetsBinding.instance.addObserver(_instance);

          await Geolocator.openAppSettings();

          // Wait for user to return
          await _instance._resumeCompleter?.future;

          // Remove the observer
          WidgetsBinding.instance.removeObserver(_instance);

          /// Recheck permission
          if (canRecall) {
            yield* getPositionStream(false);
            return;
          }
        }
      }
    }

    /// Permission has been granted. Start yielding.
    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      yield* _getPositionStream();
    } else {
      yield null;
      return;
    }
  }

  /// Start streaming user position updates
  static Stream<Position?> _getPositionStream() async* {
    /// Temporarily yield the user's last known position.
    debugPrint('Yielding the last known position.');
    _position = await Geolocator.getLastKnownPosition();
    yield _position;

    /// Start yielding new user position updates.
    await for (final position in _positionStream) {
      final distance = _calculateDistance(position);
      debugPrint('Yielding an updated position. [$distance]');

      if (distance > 70) {
        _position = position;
        yield _position;
      }
    }
  }

  /// Show dialog to inform the user and navigate to app settings
  static Future<bool?> _showPermissionDialog(BuildContext context) {
    return showDialog(
      context: context,
      builder: (ctx) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            title: const Text('Permission Required'),
            content: const Text(
              'This app needs location access to provide certain features, such as real-time navigation. '
              'Please grant location access in the app settings.',
            ),
            actions: <Widget>[
              CustomFilledButton(
                text: 'Yes, Sign me up now',
                onPressed: () => pop(ctx, true),
              ),
              SizedBox(height: 12.0.h),
              CustomOutlinedButton(
                text: 'No, do this later',
                onPressed: () => pop(ctx, false),
              ),
            ],
          ),
        );
      },
    );
  }

  static double _calculateDistance(Position position) {
    return Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      _position!.latitude,
      _position!.longitude,
    );
  }
}
