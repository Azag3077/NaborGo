// // import 'package:country_state_city/models/models.dart' as csc;
// // import 'package:flutter/cupertino.dart';
// // import 'package:flutter/material.dart';
// // import 'package:flutter_riverpod/flutter_riverpod.dart';
// //
// // final countriesFutureProvider = FutureProvider<List<cs.Country>>((ref) async {
// //   return await cs.getAllCountries();
// // });
// //
// // class CustomBottomSheet<T> extends StatelessWidget {
// //   CustomBottomSheet({
// //     Key? key,
// //     required this.title,
// //     this.items,
// //     this.selected,
// //     required this.onSelected,
// //     this.isLoading = true,
// //   }) : super(key: key);
// //   final String title;
// //   final List<T>? items;
// //   final T? selected;
// //   final ValueChanged<T> onSelected;
// //   final bool isLoading;
// //
// //   final _isSelected = ValueNotifier<T?>(null);
// //
// //   void _onSelected(T item) {
// //     onSelected(item);
// //     _isSelected.value = item;
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       color: Colors.white,
// //       padding: const EdgeInsets.symmetric(horizontal: 15.0),
// //       child: Column(
// //         mainAxisSize: MainAxisSize.min,
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: <Widget>[
// //           Center(
// //             child: Container(
// //               height: 6.0,
// //               width: 80.0,
// //               margin: const EdgeInsets.symmetric(vertical: 20.0),
// //               decoration: BoxDecoration(
// //                 color: Colors.grey.shade300,
// //                 borderRadius: BorderRadius.circular(8.0),
// //               ),
// //             ),
// //           ),
// //           Text(
// //             title,
// //             style: Theme.of(context)
// //                 .textTheme
// //                 .titleMedium!
// //                 .copyWith(fontSize: 18.0, color: Colors.grey.shade700),
// //           ),
// //           const SizedBox(height: 15.0),
// //           if (isLoading || items == null)
// //             Padding(
// //               padding: const EdgeInsets.all(8.0),
// //               child: Center(
// //                 child: SizedBox.square(
// //                   dimension: 32.0,
// //                   child: CircularProgressIndicator.adaptive(
// //                     backgroundColor: Colors.grey.shade200,
// //                   ),
// //                 ),
// //               ),
// //             )
// //           else
// //             Flexible(
// //               child: ListView.separated(
// //                 padding: const EdgeInsets.symmetric(vertical: 10.0),
// //                 shrinkWrap: true,
// //                 itemCount: items!.length,
// //                 separatorBuilder: (_, __) => const SizedBox(height: 10.0),
// //                 itemBuilder: (BuildContext context, int index) {
// //                   final item = items!.elementAt(index);
// //                   return ValueListenableBuilder<T?>(
// //                     valueListenable: _isSelected,
// //                     builder: (context, isSelected, _) {
// //                       return MaterialButton(
// //                         onPressed: () => _onSelected(item),
// //                         elevation: 0,
// //                         padding: const EdgeInsets.all(12.0),
// //                         color: (isSelected ?? selected) == item
// //                             ? Theme.of(context).primaryColor.withOpacity(.15)
// //                             : null,
// //                         shape: RoundedRectangleBorder(
// //                           borderRadius: BorderRadius.circular(10.0),
// //                           side: BorderSide(
// //                             color: Colors.grey.shade300,
// //                             width: 1.2,
// //                           ),
// //                         ),
// //                         child: Row(
// //                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                           children: <Widget>[
// //                             Text(
// //                               item.toString(),
// //                               style: TextStyle(
// //                                 color: Colors.blueGrey.shade700,
// //                                 fontWeight: FontWeight.normal,
// //                                 fontSize: 16,
// //                               ),
// //                             ),
// //                             IgnorePointer(
// //                               child: Radio(
// //                                 value: item,
// //                                 groupValue: isSelected ?? selected,
// //                                 onChanged: (_) {},
// //                                 visualDensity: const VisualDensity(
// //                                   horizontal: -4,
// //                                   vertical: -4.0,
// //                                 ),
// //                                 materialTapTargetSize:
// //                                     MaterialTapTargetSize.shrinkWrap,
// //                                 fillColor: MaterialStatePropertyAll(
// //                                   (isSelected ?? selected) == item
// //                                       ? Theme.of(context).primaryColor
// //                                       : Colors.grey.shade400,
// //                                 ),
// //                               ),
// //                             )
// //                           ],
// //                         ),
// //                       );
// //                     },
// //                   );
// //                 },
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// //
// // final _isSelectedCountryProvider =
// //     StateProvider.autoDispose<csc.Country?>((ref) => null);
// //
// // final _isSelectedStateProvider =
// //     StateProvider.autoDispose<csc.State?>((ref) => null);
// //
// // final _isSelectedCityProvider =
// //     StateProvider.autoDispose<csc.City?>((ref) => null);
// //
// // final _searchProvider = StateProvider.autoDispose<String>((ref) => '');
// //
// // class CountryBottomSheet extends ConsumerStatefulWidget {
// //   const CountryBottomSheet({
// //     Key? key,
// //     this.selected,
// //     required this.onSelected,
// //   }) : super(key: key);
// //   final csc.Country? selected;
// //   final ValueChanged<csc.Country> onSelected;
// //
// //   @override
// //   ConsumerState<CountryBottomSheet> createState() => _CountryBottomSheetState();
// // }
// //
// // class _CountryBottomSheetState extends ConsumerState<CountryBottomSheet> {
// //   final _searchController = TextEditingController();
// //
// //   @override
// //   void initState() {
// //     _searchController.addListener(() => ref
// //         .read(_searchProvider.notifier)
// //         .update((state) => _searchController.text));
// //     super.initState();
// //   }
// //
// //   @override
// //   void dispose() {
// //     _searchController.dispose();
// //     super.dispose();
// //   }
// //
// //   void _onSelected(BuildContext context, WidgetRef ref, csc.Country country) {
// //     widget.onSelected(country);
// //     ref.read(_isSelectedCountryProvider.notifier).update((state) => country);
// //
// //     Future.delayed(const Duration(milliseconds: 500))
// //         .then((value) => pop(context));
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final countriesFuture = ref.watch(countriesFutureProvider);
// //     final isSelected = ref.watch(_isSelectedCountryProvider);
// //     final search = ref.watch(_searchProvider);
// //
// //     return BottomSheet(
// //       enableDrag: false,
// //       onClosing: () {},
// //       builder: (_) {
// //         return Container(
// //           color: Colors.white,
// //           padding: const EdgeInsets.symmetric(horizontal: 15.0),
// //           child: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: <Widget>[
// //               Center(
// //                 child: Container(
// //                   height: 6.0,
// //                   width: 80.0,
// //                   margin: const EdgeInsets.symmetric(vertical: 20.0),
// //                   decoration: BoxDecoration(
// //                     color: Colors.grey.shade300,
// //                     borderRadius: BorderRadius.circular(8.0),
// //                   ),
// //                 ),
// //               ),
// //               Text(
// //                 LocaleKeys.selectCountry.tr(),
// //                 style: Theme.of(context)
// //                     .textTheme
// //                     .titleMedium!
// //                     .copyWith(fontSize: 20.0),
// //               ),
// //               CustomSearchbar(
// //                 controller: _searchController,
// //                 margin: const EdgeInsets.symmetric(vertical: 15.0),
// //                 prefixIcon: const Icon(
// //                   CupertinoIcons.search,
// //                   color: Colors.grey,
// //                 ),
// //                 hintText: LocaleKeys.searchCountry.tr(),
// //                 borderRadius: BorderRadius.circular(30.0),
// //               ),
// //               Expanded(
// //                 child: countriesFuture.when(
// //                   data: (countries) {
// //                     final sorted = countries.where((country) => country.name
// //                         .toLowerCase()
// //                         .contains(search.toLowerCase()));
// //                     if (sorted.isEmpty) {
// //                       return Center(
// //                         child: Padding(
// //                           padding:
// //                               const EdgeInsets.only(top: 50.0, bottom: 100.0),
// //                           child: Text(LocaleKeys.nothingFound.tr()),
// //                         ),
// //                       );
// //                     }
// //                     return ListView.separated(
// //                       padding: const EdgeInsets.symmetric(vertical: 10.0),
// //                       shrinkWrap: true,
// //                       itemCount: sorted.length,
// //                       separatorBuilder: (_, __) => const SizedBox(height: 10.0),
// //                       itemBuilder: (BuildContext context, int index) {
// //                         final country = sorted.elementAt(index);
// //
// //                         return MaterialButton(
// //                           onPressed: () => _onSelected(context, ref, country),
// //                           elevation: 0,
// //                           padding: const EdgeInsets.only(
// //                               left: 15.0, top: 2.0, bottom: 2.0),
// //                           color: (isSelected ?? widget.selected) == country
// //                               ? Theme.of(context).primaryColor.withOpacity(.15)
// //                               : null,
// //                           shape: RoundedRectangleBorder(
// //                             borderRadius: BorderRadius.circular(10.0),
// //                             side: BorderSide(
// //                               color: Colors.grey.shade300,
// //                               width: 1.2,
// //                             ),
// //                           ),
// //                           child: Row(
// //                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                             children: <Widget>[
// //                               Text(country.flag),
// //                               const SizedBox(width: 10.0),
// //                               Expanded(
// //                                 child: Text(
// //                                   '${country.name} (${country.phoneCode.startsWith('+') ? '' : '+'}${country.phoneCode})',
// //                                   style: TextStyle(
// //                                     color: Colors.blueGrey.shade700,
// //                                     fontWeight: FontWeight.normal,
// //                                     fontSize: 16.0,
// //                                   ),
// //                                 ),
// //                               ),
// //                               IgnorePointer(
// //                                 child: Radio(
// //                                   value: country,
// //                                   groupValue: isSelected ?? widget.selected,
// //                                   onChanged: (_) {},
// //                                   fillColor: MaterialStatePropertyAll(
// //                                     (isSelected ?? widget.selected) == country
// //                                         ? Theme.of(context).primaryColor
// //                                         : Colors.grey.shade400,
// //                                   ),
// //                                 ),
// //                               )
// //                             ],
// //                           ),
// //                         );
// //                       },
// //                     );
// //                   },
// //                   error: (_, __) {
// //                     return Center(
// //                       child: Column(
// //                         mainAxisAlignment: MainAxisAlignment.center,
// //                         children: <Widget>[
// //                           Text(LocaleKeys.unexpectedErrorMessage.tr()),
// //                           const SizedBox(height: 15.0),
// //                           Text(_.toString()),
// //                         ],
// //                       ),
// //                     );
// //                   },
// //                   loading: () {
// //                     return Padding(
// //                       padding: const EdgeInsets.all(15.0),
// //                       child: Center(
// //                         child: SizedBox.square(
// //                           dimension: 24.0,
// //                           child: CircularProgressIndicator.adaptive(
// //                             backgroundColor: Colors.grey.shade200,
// //                             strokeWidth: 2.5,
// //                           ),
// //                         ),
// //                       ),
// //                     );
// //                   },
// //                 ),
// //               ),
// //             ],
// //           ),
// //         );
// //       },
// //       // child: Container(
// //       //   color: Colors.white,
// //       //   constraints: BoxConstraints(
// //       //     minHeight: 200,
// //       //   ),
// //       //   padding: const EdgeInsets.symmetric(horizontal: 15.0),
// //       //   child: Column(
// //       //     mainAxisSize: MainAxisSize.min,
// //       //     crossAxisAlignment: CrossAxisAlignment.start,
// //       //     children: <Widget>[
// //       //       Center(
// //       //         child: Container(
// //       //           height: 6.0,
// //       //           width: 80.0,
// //       //           margin: const EdgeInsets.symmetric(vertical: 20.0),
// //       //           decoration: BoxDecoration(
// //       //             color: Colors.grey.shade300,
// //       //             borderRadius: BorderRadius.circular(8.0),
// //       //           ),
// //       //         ),
// //       //       ),
// //       //       Text(
// //       //         'Select Country',
// //       //         style: Theme.of(context)
// //       //             .textTheme
// //       //             .titleMedium!
// //       //             .copyWith(fontSize: 20.0),
// //       //       ),
// //       //       CustomSearchbar(
// //       //         controller: _searchController,
// //       //         margin: const EdgeInsets.symmetric(vertical: 15.0),
// //       //         prefixIcon: const Icon(
// //       //           CupertinoIcons.search,
// //       //           color: Colors.grey,
// //       //         ),
// //       //         hintText: 'Search country',
// //       //         borderRadius: BorderRadius.circular(30.0),
// //       //       ),
// //       //       Expanded(
// //       //         child: countriesFuture.when(
// //       //           data: (countries) {
// //       //             final sorted = countries.where((country) =>
// //       //                 country.name.toLowerCase().contains(search.toLowerCase()));
// //       //             if (sorted.isEmpty) {
// //       //               return const Center(
// //       //                 child: Padding(
// //       //                   padding: EdgeInsets.only(top: 50.0, bottom: 100.0),
// //       //                   child: Text('Nothing found'),
// //       //                 ),
// //       //               );
// //       //             }
// //       //             return ListView.separated(
// //       //               padding: const EdgeInsets.symmetric(vertical: 10.0),
// //       //               shrinkWrap: true,
// //       //               itemCount: sorted.length,
// //       //               separatorBuilder: (_, __) => const SizedBox(height: 10.0),
// //       //               itemBuilder: (BuildContext context, int index) {
// //       //                 final country = sorted.elementAt(index);
// //       //
// //       //                 return MaterialButton(
// //       //                   onPressed: () => _onSelected(context, ref, country),
// //       //                   elevation: 0,
// //       //                   padding: const EdgeInsets.only(
// //       //                       left: 15.0, top: 2.0, bottom: 2.0),
// //       //                   color: (isSelected ?? widget.selected) == country
// //       //                       ? Theme.of(context).primaryColor.withOpacity(.15)
// //       //                       : null,
// //       //                   shape: RoundedRectangleBorder(
// //       //                     borderRadius: BorderRadius.circular(10.0),
// //       //                     side: BorderSide(
// //       //                       color: Colors.grey.shade300,
// //       //                       width: 1.2,
// //       //                     ),
// //       //                   ),
// //       //                   child: Row(
// //       //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //       //                     children: <Widget>[
// //       //                       Text(country.flag),
// //       //                       const SizedBox(width: 10.0),
// //       //                       Expanded(
// //       //                         child: Text(
// //       //                           '${country.name} (${country.phoneCode.startsWith('+') ? '' : '+'}${country.phoneCode})',
// //       //                           style: TextStyle(
// //       //                             color: Colors.blueGrey.shade700,
// //       //                             fontWeight: FontWeight.normal,
// //       //                             fontSize: 16.0,
// //       //                           ),
// //       //                         ),
// //       //                       ),
// //       //                       IgnorePointer(
// //       //                         child: Radio(
// //       //                           value: country,
// //       //                           groupValue: isSelected ?? widget.selected,
// //       //                           onChanged: (_) {},
// //       //                           fillColor: MaterialStatePropertyAll(
// //       //                             (isSelected ?? widget.selected) == country
// //       //                                 ? Theme.of(context).primaryColor
// //       //                                 : Colors.grey.shade400,
// //       //                           ),
// //       //                         ),
// //       //                       )
// //       //                     ],
// //       //                   ),
// //       //                 );
// //       //               },
// //       //             );
// //       //           },
// //       //           error: (_, __) {
// //       //             return Center(
// //       //               child: Column(
// //       //                 mainAxisAlignment: MainAxisAlignment.center,
// //       //                 children: <Widget>[
// //       //                   const Text('An error occurred. Please try again.'),
// //       //                   const SizedBox(height: 15.0),
// //       //                   Text(_.toString()),
// //       //                 ],
// //       //               ),
// //       //             );
// //       //           },
// //       //           loading: () {
// //       //             return Padding(
// //       //               padding: const EdgeInsets.all(15.0),
// //       //               child: Center(
// //       //                 child: SizedBox.square(
// //       //                   dimension: 24.0,
// //       //                   child: CircularProgressIndicator.adaptive(
// //       //                     backgroundColor: Colors.grey.shade200,
// //       //                     strokeWidth: 2.5,
// //       //                   ),
// //       //                 ),
// //       //               ),
// //       //             );
// //       //           },
// //       //         ),
// //       //       ),
// //       //     ],
// //       //   ),
// //       // ),
// //     );
// //   }
// // }
// //
// // class StateBottomSheet extends ConsumerStatefulWidget {
// //   const StateBottomSheet({
// //     Key? key,
// //     this.selected,
// //     required this.onSelected,
// //     required this.country,
// //   }) : super(key: key);
// //   final csc.State? selected;
// //   final ValueChanged<csc.State> onSelected;
// //   final csc.Country country;
// //
// //   @override
// //   ConsumerState<StateBottomSheet> createState() => _StateBottomSheetState();
// // }
// //
// // class _StateBottomSheetState extends ConsumerState<StateBottomSheet> {
// //   final _searchController = TextEditingController();
// //
// //   @override
// //   void initState() {
// //     _searchController.addListener(() => ref
// //         .read(_searchProvider.notifier)
// //         .update((state) => _searchController.text));
// //     super.initState();
// //   }
// //
// //   @override
// //   void dispose() {
// //     _searchController.dispose();
// //     super.dispose();
// //   }
// //
// //   void _onSelected(BuildContext context, WidgetRef ref, csc.State state) {
// //     widget.onSelected(state);
// //     ref.read(_isSelectedStateProvider.notifier).update((_) => state);
// //
// //     Future.delayed(const Duration(milliseconds: 500))
// //         .then((value) => pop(context));
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final statesFuture = ref.watch(statesFutureProvider(widget.country));
// //     final isSelected = ref.watch(_isSelectedStateProvider);
// //     final search = ref.watch(_searchProvider);
// //
// //     return Container(
// //       color: Colors.white,
// //       padding: const EdgeInsets.symmetric(horizontal: 15.0),
// //       child: Column(
// //         mainAxisSize: MainAxisSize.min,
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: <Widget>[
// //           Center(
// //             child: Container(
// //               height: 6.0,
// //               width: 80.0,
// //               margin: const EdgeInsets.symmetric(vertical: 20.0),
// //               decoration: BoxDecoration(
// //                 color: Colors.grey.shade300,
// //                 borderRadius: BorderRadius.circular(8.0),
// //               ),
// //             ),
// //           ),
// //           Text(
// //             LocaleKeys.selectState.tr(),
// //             style: Theme.of(context)
// //                 .textTheme
// //                 .titleMedium!
// //                 .copyWith(fontSize: 20.0),
// //           ),
// //           CustomSearchbar(
// //             controller: _searchController,
// //             margin: const EdgeInsets.symmetric(vertical: 15.0),
// //             prefixIcon: const Icon(
// //               CupertinoIcons.search,
// //               color: Colors.grey,
// //             ),
// //             hintText: LocaleKeys.searchState.tr(),
// //             borderRadius: BorderRadius.circular(30.0),
// //           ),
// //           Expanded(
// //             child: statesFuture.when(
// //               data: (countries) {
// //                 final sorted = countries.where((state) =>
// //                     state.name.toLowerCase().contains(search.toLowerCase()));
// //                 if (sorted.isEmpty) {
// //                   return Center(
// //                     child: Padding(
// //                       padding: const EdgeInsets.only(top: 50.0, bottom: 100.0),
// //                       child: Text(LocaleKeys.nothingFound.tr()),
// //                     ),
// //                   );
// //                 }
// //                 return ListView.separated(
// //                   padding: const EdgeInsets.symmetric(vertical: 10.0),
// //                   shrinkWrap: true,
// //                   itemCount: sorted.length,
// //                   separatorBuilder: (_, __) => const SizedBox(height: 10.0),
// //                   itemBuilder: (BuildContext context, int index) {
// //                     final state = sorted.elementAt(index);
// //
// //                     return MaterialButton(
// //                       onPressed: () => _onSelected(context, ref, state),
// //                       elevation: 0,
// //                       padding: const EdgeInsets.only(
// //                           left: 15.0, top: 2.0, bottom: 2.0),
// //                       color: (isSelected ?? widget.selected) == state
// //                           ? Theme.of(context).primaryColor.withOpacity(.15)
// //                           : null,
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(10.0),
// //                         side: BorderSide(
// //                           color: Colors.grey.shade300,
// //                           width: 1.2,
// //                         ),
// //                       ),
// //                       child: Row(
// //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                         children: <Widget>[
// //                           Expanded(
// //                             child: Text(
// //                               state.name,
// //                               style: TextStyle(
// //                                 color: Colors.blueGrey.shade700,
// //                                 fontWeight: FontWeight.normal,
// //                                 fontSize: 16.0,
// //                               ),
// //                             ),
// //                           ),
// //                           IgnorePointer(
// //                             child: Radio(
// //                               value: state,
// //                               groupValue: isSelected ?? widget.selected,
// //                               onChanged: (_) {},
// //                               fillColor: MaterialStatePropertyAll(
// //                                 (isSelected ?? widget.selected) == state
// //                                     ? Theme.of(context).primaryColor
// //                                     : Colors.grey.shade400,
// //                               ),
// //                             ),
// //                           )
// //                         ],
// //                       ),
// //                     );
// //                   },
// //                 );
// //               },
// //               error: (_, __) {
// //                 return Center(
// //                   child: Column(
// //                     mainAxisAlignment: MainAxisAlignment.center,
// //                     children: <Widget>[
// //                       Text(LocaleKeys.unexpectedErrorMessage.tr()),
// //                       const SizedBox(height: 15.0),
// //                       Text(_.toString()),
// //                     ],
// //                   ),
// //                 );
// //               },
// //               loading: () {
// //                 return Padding(
// //                   padding: const EdgeInsets.all(15.0),
// //                   child: Center(
// //                     child: SizedBox.square(
// //                       dimension: 24.0,
// //                       child: CircularProgressIndicator.adaptive(
// //                         backgroundColor: Colors.grey.shade200,
// //                         strokeWidth: 2.5,
// //                       ),
// //                     ),
// //                   ),
// //                 );
// //               },
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// //
// // class CityBottomSheet extends ConsumerStatefulWidget {
// //   const CityBottomSheet({
// //     Key? key,
// //     this.selected,
// //     required this.onSelected,
// //     required this.state,
// //   }) : super(key: key);
// //   final csc.City? selected;
// //   final ValueChanged<csc.City> onSelected;
// //   final csc.State state;
// //
// //   @override
// //   ConsumerState<CityBottomSheet> createState() => _CityBottomSheetState();
// // }
// //
// // class _CityBottomSheetState extends ConsumerState<CityBottomSheet> {
// //   final _searchController = TextEditingController();
// //
// //   @override
// //   void initState() {
// //     _searchController.addListener(() => ref
// //         .read(_searchProvider.notifier)
// //         .update((city) => _searchController.text));
// //     super.initState();
// //   }
// //
// //   @override
// //   void dispose() {
// //     _searchController.dispose();
// //     super.dispose();
// //   }
// //
// //   void _onSelected(BuildContext context, WidgetRef ref, csc.City city) {
// //     widget.onSelected(city);
// //     ref.read(_isSelectedCityProvider.notifier).update((_) => city);
// //
// //     Future.delayed(const Duration(milliseconds: 500))
// //         .then((value) => pop(context));
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final citiesFuture = ref.watch(citiesFutureProvider(widget.state));
// //     final isSelected = ref.watch(_isSelectedCityProvider);
// //     final search = ref.watch(_searchProvider);
// //
// //     return Container(
// //       color: Colors.white,
// //       padding: const EdgeInsets.symmetric(horizontal: 15.0),
// //       child: Column(
// //         mainAxisSize: MainAxisSize.min,
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: <Widget>[
// //           Center(
// //             child: Container(
// //               height: 6.0,
// //               width: 80.0,
// //               margin: const EdgeInsets.symmetric(vertical: 20.0),
// //               decoration: BoxDecoration(
// //                 color: Colors.grey.shade300,
// //                 borderRadius: BorderRadius.circular(8.0),
// //               ),
// //             ),
// //           ),
// //           Text(
// //             LocaleKeys.selectCity.tr(),
// //             style: Theme.of(context)
// //                 .textTheme
// //                 .titleMedium!
// //                 .copyWith(fontSize: 20.0),
// //           ),
// //           CustomSearchbar(
// //             controller: _searchController,
// //             margin: const EdgeInsets.symmetric(vertical: 15.0),
// //             prefixIcon: const Icon(
// //               CupertinoIcons.search,
// //               color: Colors.grey,
// //             ),
// //             hintText: LocaleKeys.searchCity.tr(),
// //             borderRadius: BorderRadius.circular(30.0),
// //           ),
// //           Expanded(
// //             child: citiesFuture.when(
// //               data: (countries) {
// //                 final sorted = countries.where((city) =>
// //                     city.name.toLowerCase().contains(search.toLowerCase()));
// //                 if (sorted.isEmpty) {
// //                   return Center(
// //                     child: Padding(
// //                       padding: const EdgeInsets.only(top: 50.0, bottom: 100.0),
// //                       child: Text(LocaleKeys.nothingFound.tr()),
// //                     ),
// //                   );
// //                 }
// //                 return ListView.separated(
// //                   padding: const EdgeInsets.symmetric(vertical: 10.0),
// //                   shrinkWrap: true,
// //                   itemCount: sorted.length,
// //                   separatorBuilder: (_, __) => const SizedBox(height: 10.0),
// //                   itemBuilder: (BuildContext context, int index) {
// //                     final city = sorted.elementAt(index);
// //
// //                     return MaterialButton(
// //                       onPressed: () => _onSelected(context, ref, city),
// //                       elevation: 0,
// //                       padding: const EdgeInsets.only(
// //                           left: 15.0, top: 2.0, bottom: 2.0),
// //                       color: (isSelected ?? widget.selected) == city
// //                           ? Theme.of(context).primaryColor.withOpacity(.15)
// //                           : null,
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(10.0),
// //                         side: BorderSide(
// //                           color: Colors.grey.shade300,
// //                           width: 1.2,
// //                         ),
// //                       ),
// //                       child: Row(
// //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                         children: <Widget>[
// //                           Expanded(
// //                             child: Text(
// //                               city.name,
// //                               style: TextStyle(
// //                                 color: Colors.blueGrey.shade700,
// //                                 fontWeight: FontWeight.normal,
// //                                 fontSize: 16.0,
// //                               ),
// //                             ),
// //                           ),
// //                           IgnorePointer(
// //                             child: Radio(
// //                               value: city,
// //                               groupValue: isSelected ?? widget.selected,
// //                               onChanged: (_) {},
// //                               fillColor: MaterialStatePropertyAll(
// //                                 (isSelected ?? widget.selected) == city
// //                                     ? Theme.of(context).primaryColor
// //                                     : Colors.grey.shade400,
// //                               ),
// //                             ),
// //                           )
// //                         ],
// //                       ),
// //                     );
// //                   },
// //                 );
// //               },
// //               error: (_, __) {
// //                 return Center(
// //                   child: Column(
// //                     mainAxisAlignment: MainAxisAlignment.center,
// //                     children: <Widget>[
// //                       Text(LocaleKeys.unexpectedErrorMessage.tr()),
// //                       const SizedBox(height: 15.0),
// //                       Text(_.toString()),
// //                     ],
// //                   ),
// //                 );
// //               },
// //               loading: () {
// //                 return Padding(
// //                   padding: const EdgeInsets.all(15.0),
// //                   child: Center(
// //                     child: SizedBox.square(
// //                       dimension: 24.0,
// //                       child: CircularProgressIndicator.adaptive(
// //                         backgroundColor: Colors.grey.shade200,
// //                         strokeWidth: 2.5,
// //                       ),
// //                     ),
// //                   ),
// //                 );
// //               },
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'package:country_state_city/country_state_city.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// final imagesProvider = StateProvider<List<PlatformFile>>((ref) => []);
// final pageIndexProvider = StateProvider<int>((ref) => 0);
// final selectedCategoryProvider = StateProvider<String?>((ref) => null);
// final selectedCategoriesProvider = StateProvider<List<String>>((ref) => []);
//
// final countriesFutureProvider = FutureProvider<List<Country>>((ref) async {
//   return await getAllCountries();
// });
//
// final statesFutureProvider =
//     FutureProvider.family<List<State>, Country>((ref, country) async {
//   return await getStatesOfCountry(country.isoCode);
// });
//
// final citiesFutureProvider =
//     FutureProvider.family<List<City>, State>((ref, state) async {
//   return await getStateCities(state.countryCode, state.isoCode);
// });
