import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'unattended_order_count_notifier.dart';
class TabIconWithBadge extends ConsumerStatefulWidget {

  final Widget icon;

  const TabIconWithBadge({super.key, required this.icon});

  @override
  ConsumerState<TabIconWithBadge> createState() => _TabIconWithBadgeState();
}

class _TabIconWithBadgeState extends ConsumerState<TabIconWithBadge> with WidgetsBindingObserver{

  @override 
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed){
       final notifier = ref.read(unattendedOrderCountProvider.notifier);
       notifier.loadFromStorage();
    }
    super.didChangeAppLifecycleState(state);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(unattendedOrderCountProvider);
    final count = state.count;
    
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.icon,
        if (count > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                count > 99 ? '99+' : '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}