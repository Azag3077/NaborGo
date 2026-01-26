import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../utils/providers.dart';
import '../screens/home_screen/customer/provider.dart'
    show homeServicesFutureProvider;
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
      if (perm == LocationPermission.whileInUse ||
          perm == LocationPermission.always) {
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

      if (perm == LocationPermission.whileInUse ||
          perm == LocationPermission.always) {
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

    final bool isPermanentlyDenied =
        _permission == LocationPermission.deniedForever;

    // Otherwise show a full-screen persistent overlay asking user to enable.
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Location icon with decorative circle
                Container(
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_on,
                    size: 80,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 32),

                // Title
                Text(
                  'Location Access Required',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Description
                Text(
                  isPermanentlyDenied
                      ? 'Location permission has been permanently denied. Please enable it in Settings to use NaborGo.'
                      : 'NaborGo needs your location to:',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),

                if (!isPermanentlyDenied) ...[
                  const SizedBox(height: 24),
                  // Feature list
                  _FeatureItem(
                    icon: Icons.search,
                    title: 'Find nearby vendors and services',
                  ),
                  const SizedBox(height: 12),
                  _FeatureItem(
                    icon: Icons.people,
                    title: 'See neighborhood posts and requests',
                  ),
                  const SizedBox(height: 12),
                  _FeatureItem(
                    icon: Icons.handshake,
                    title: 'Connect with local helpers',
                  ),
                ],

                const SizedBox(height: 32),

                // Action button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _checking ? null : _requestPermission,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _checking
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            isPermanentlyDenied
                                ? 'Open Settings'
                                : 'Enable Location',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 16),

                // Privacy note
                Text(
                  'Your location is only used to show nearby services and will never be shared without your permission.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A widget that displays a feature item with an icon and title
class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
