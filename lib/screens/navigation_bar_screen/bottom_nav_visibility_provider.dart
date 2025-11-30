import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider that tracks whether the bottom navigation bar should be visible
/// based on scroll direction in the community tab
final bottomNavVisibilityProvider = StateProvider<bool>((ref) => true);
