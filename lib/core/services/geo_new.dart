import 'dart:async';

import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';

// removed in-handler permission dialog; app-level PermissionGate handles prompting

class NotificationHandler with WidgetsBindingObserver {
  NotificationHandler();

  Position? _position;

  final _positionStream = Geolocator.getPositionStream(
    locationSettings: const LocationSettings(distanceFilter: 100),
  );

  // Stream subscription to hold the position stream reference
  StreamSubscription<Position>? _positionStreamSubscription;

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
    /// Check the location permission status.
    LocationPermission permission = await Geolocator.checkPermission();
    debugPrint('[Permission Check Result]: $permission');

    /// Permission not granted yet, request for it.
    if (permission == LocationPermission.denied) {
      await Future.delayed(const Duration(seconds: 1));
      permission = await Geolocator.requestPermission();
      debugPrint('[Permission Request Result]: $permission');
    }

    // If permission has been permanently denied we do not show an
    // inline dialog here. The global PermissionGate overlay will
    // instruct the user to enable permissions (and open app settings).
    // Return early to avoid attempting to start the position stream.
    if (permission == LocationPermission.deniedForever) {
      return;
    }

    /// Permission has been granted. Start yielding.
    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      return _getPositionStream(callback);
    } else {
      return;
    }
  }

  /// Start streaming user position updates
  Future<void> _getPositionStream(ValueChanged<Position?> callback) async {
    /// Temporarily yield the user's last known position.
    debugPrint('Yielding the last known position.');
    _position = await Geolocator.getLastKnownPosition();
    callback(_position);

    /// Start yielding new user position updates.
    await for (final position in _positionStream) {
      final distance = _calculateDistance(position);
      debugPrint('Yielding an updated position. [$distance]');

      if (distance > 70) {
        _position = position;
        callback(_position);
      }
    }

    _positionStreamSubscription = _positionStream.listen((position) {
      final distance = _calculateDistance(position);
      debugPrint('Yielding an updated position. [$distance]');

      if (distance > 70) {
        _position = position;
        callback(_position);
      }
    });
  }

  void getPositionUpdatesIfPermissionIsAllowed(
      ValueChanged<Position?> callback) {}

  Stream<int> streamEverySecond() async* {
    int counter = 0;
    // Stream that emits a value every second
    await for (var _ in Stream.periodic(const Duration(seconds: 1))) {
      yield counter++; // Emit the current counter and increment it
    }
  }

  // _showPermissionDialog removed: permission UX is handled by app-level
  // PermissionGate overlay so we avoid duplicate blocking dialogs here.

  double _calculateDistance(Position position) {
    return Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      _position!.latitude,
      _position!.longitude,
    );
  }

  /// Dispose method to clean up resources
  void dispose() {
    /// Cancel the position stream subscription when the handler is disposed
    _positionStreamSubscription?.cancel();

    /// Remove lifecycle observer
    WidgetsBinding.instance.removeObserver(this);
  }
}
