// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../../../constants/color_constants.dart';
// import '../../../../data/models/customer_orders.dart';
// import 'page.dart';
// import 'provider.dart';
//
// final _isInitializedStateProvider = StateProvider.autoDispose<bool>((_) => false);
//
// class CustomerRegularOrderDetailsPrePage extends ConsumerStatefulWidget {
//   const CustomerRegularOrderDetailsPrePage({super.key});
//
//   static const routeName = 'customer-regular-order-details-pre';
//
//   @override
//   ConsumerState<CustomerRegularOrderDetailsPrePage> createState() =>
//       _CustomerRegularOrderDetailsPrePageState();
// }
//
// class _CustomerRegularOrderDetailsPrePageState
//     extends ConsumerState<CustomerRegularOrderDetailsPrePage> {
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final orderDetails =
//           ModalRoute.of(context)!.settings.arguments as OrderDetails;
//       ref.read(orderDetailsStateProvider.notifier).state = orderDetails;
//       ref.read(_isInitializedStateProvider.notifier).state = true;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isInitialized = ref.watch(_isInitializedStateProvider);
//
//     if (!isInitialized) {
//       return Center(
//         child: CircularProgressIndicator(
//           color: epicBlue,
//           strokeCap: StrokeCap.round,
//           backgroundColor: Theme.of(context).colorScheme.primaryContainer,
//         ),
//       );
//     }
//     return const CustomerRegularOrderDetailsPage();
//   }
// }
