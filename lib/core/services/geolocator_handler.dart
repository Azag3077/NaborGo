import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';

import '../../../components/buttons.dart';
import '../../../main.dart';
import '../../../routers/router.dart';

class GeolocatorHandler with WidgetsBindingObserver {
  GeolocatorHandler() {
    WidgetsBinding.instance.addObserver(this);
  }

  Position? _position;

  // Stream subscription to hold the position stream reference
  StreamSubscription<Position>? _positionStreamSubscription;

  final _positionStream = Geolocator.getPositionStream(
    locationSettings: const LocationSettings(distanceFilter: 100),
  );

  Completer<void>? _resumeCompleter;

  /// Lifecycle event handler to detect when the app is resumed
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _resumeCompleter != null) {
      _resumeCompleter?.complete();
      _resumeCompleter = null;
    }

    // Handle lifecycle event where app goes to background
    if (state == AppLifecycleState.paused) {
      // Cancel the position stream when the app goes into background
      _positionStreamSubscription?.cancel();
    }
  }

  /// Stream user position if permission is granted
  Future<void> getPositionStream(
    ValueChanged<Position?> callback, [
    bool canRecall = true,
  ]) async {
    try {
      /// Check the location permission status.
      LocationPermission permission = await Geolocator.checkPermission();
      debugPrint('[Permission Check Result]: $permission');

      /// Permission not granted yet, request for it.
      if (permission == LocationPermission.denied) {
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
            _resumeCompleter = Completer<void>();

            await Geolocator.openAppSettings();

            /// Wait for user to return
            await _resumeCompleter?.future;

            /// Recheck permission
            if (canRecall) {
              return getPositionStream(callback, false);
            }
          }
        }
      }

      /// Permission has been granted. Start yielding.
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        return _getPositionStream(callback);
      }
    } catch (e, st) {
      // Defensive: avoid bubbling platform/permission exceptions to the
      // UI layer. When the system permission prompt is shown the
      // underlying platform APIs can sometimes throw; swallow and
      // log the error and return a null position so callers don't
      // transition into a global error state.
      debugPrint('[GeolocatorHandler] permission flow failed: $e');
      debugPrint(st.toString());
      // best-effort: notify app that we couldn't obtain a position
      if (navigatorKey.currentContext != null) {
        try {
          callback(null);
        } catch (_) {}
      }
      return;
    }
  }

  /// Start streaming user position updates
  Future<void> _getPositionStream(ValueChanged<Position?> callback) async {
    /// Temporarily yield the user's last known position.
    try {
      debugPrint('Yielding the last known position.');
      final last = await Geolocator.getLastKnownPosition();
      try {
        callback(last);
      } catch (_) {}

      _positionStreamSubscription = _positionStream.listen((position) {
        try {
          final distance = _calculateDistance(position);
          debugPrint('Yielding an updated position. [$distance]');

          if (distance == null || distance > 70) {
            _position = position;
            callback(_position);
          }
        } catch (e, st) {
          debugPrint('[GeolocatorHandler] stream error: $e');
          debugPrint(st.toString());
        }
      }, onError: (Object err) {
        debugPrint('[GeolocatorHandler] position stream emitted error: $err');
      });
    } catch (e, st) {
      debugPrint('[GeolocatorHandler] failed to start position stream: $e');
      debugPrint(st.toString());
      try {
        callback(null);
      } catch (_) {}
    }
  }

  /// Show dialog to inform the user and navigate to app settings
  Future<bool?> _showPermissionDialog(BuildContext context) {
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

  double? _calculateDistance(Position position) {
    if (_position == null) return null;

    return Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      _position!.latitude,
      _position!.longitude,
    );
  }

  /// Dispose method to clean up resources
  void onDispose() {
    /// Cancel the position stream subscription when the handler is disposed
    _positionStreamSubscription?.cancel();

    /// Remove lifecycle observer
    WidgetsBinding.instance.removeObserver(this);
  }
}
