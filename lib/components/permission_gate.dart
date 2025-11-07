import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../utils/providers.dart';
import '../screens/home_screen/customer/provider.dart' show homeServicesFutureProvider;
import '../pages/help_feed/community/provider.dart' show communityTabProvider;

/// A full-screen gate that blocks the app until location permission is granted.
///
/// When permission is granted the gate fetches the current position and writes
/// it into `positionStateProvider` so the rest of the app can continue.
class PermissionGate extends ConsumerStatefulWidget {
  const PermissionGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends ConsumerState<PermissionGate>
    with WidgetsBindingObserver {
  LocationPermission? _permission;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermission();
    }
  }

  Future<void> _checkPermission() async {
    setState(() => _checking = true);
    try {
      final LocationPermission perm = await Geolocator.checkPermission();
      setState(() => _permission = perm);
      if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
        // Ensure we have a current position stored so downstream providers can use it.
        try {
          final pos = await Geolocator.getCurrentPosition();
          ref.read(positionStateProvider.notifier).state = pos;
          // Invalidate common home providers so they re-fetch immediately
          // after permissions are granted and position is available.
          try {
            ref.invalidate(homeServicesFutureProvider);
            ref.invalidate(communityTabProvider);
            ref.invalidate(pendingActionsProvider);
          } catch (_) {}
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('[PermissionGate] check failed: $e');
    } finally {
      setState(() => _checking = false);
    }
  }

  Future<void> _requestPermission() async {
    setState(() => _checking = true);
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }

      setState(() => _permission = perm);

      if (perm == LocationPermission.deniedForever) {
        // Open app settings so user can enable permission.
        await Geolocator.openAppSettings();
        // We'll re-check when app is resumed.
        return;
      }

      if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
        try {
          final pos = await Geolocator.getCurrentPosition();
          ref.read(positionStateProvider.notifier).state = pos;
          // Refresh common home providers when permission is granted
          try {
            ref.invalidate(homeServicesFutureProvider);
            ref.invalidate(communityTabProvider);
            ref.invalidate(pendingActionsProvider);
          } catch (_) {}
        } catch (e) {
          debugPrint('[PermissionGate] getCurrentPosition failed: $e');
        }
      }
    } catch (e) {
      debugPrint('[PermissionGate] request failed: $e');
    } finally {
      setState(() => _checking = false);
    }
  }

  bool get _isGranted =>
      _permission == LocationPermission.whileInUse ||
      _permission == LocationPermission.always;

  @override
  Widget build(BuildContext context) {
    // If permission is granted, show the child (normal app UI).
    if (_isGranted) return widget.child;

    // Otherwise show a full-screen persistent overlay asking user to enable.
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_on_outlined, size: 96, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 18),
              Text(
                'Location permission required',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'We need your location to show nearby services and avoid errors. Please grant location access to continue.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _checking ? null : _requestPermission,
                child: _checking
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Enable location'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () async {
                  // If user wants to continue without granting, we keep them here.
                  // Optionally we could allow limited access; for now do nothing.
                },
                child: const Text('Not now'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
