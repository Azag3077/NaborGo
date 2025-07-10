import 'package:country_state_city/models/country.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/list_view.dart';
import '../../routers/router.dart';
import '../../utils/enums.dart';
import '../../utils/providers.dart';
import '../kyc_step_2_take_photo_intro/page.dart';

final kycStep1DocTypeSelectionPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.country,
    this.docType,
  });

  final Country? country;
  final DocumentType? docType;

  _State copyWith({
    DocumentType? docType,
    Country? country,
  }) {
    return _State(
      country: country ?? this.country,
      docType: docType ?? this.docType,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  @override
  _State build() => const _State();

  /// Currently not in use
  Future<void> onTapState(BuildContext context) async {
    final country = await showModalBottomSheet<Country?>(
      context: context,
      elevation: 0,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => AsyncListViewBottomSheet<Country>(
        title: 'Select Country/Region',
        provider: countriesFutureProvider,
        textBuilder: (country) => country.name,
        leadingBuilder: (country) => Text(
          country.flag,
          style: TextStyle(fontSize: 20.0.spMin),
        ),
        isSelected: (country) => country.isoCode == state.country?.isoCode,
        filterItems: (e, s) => e.name.toLowerCase().contains(s.toLowerCase()),
        sort: (a, b) => a.name.compareTo(b.name),
      ),
    );

    if (!context.mounted || country is! Country) return;

    state = state.copyWith(country: country);
  }

  void onSelectedDocType(DocumentType choice) =>
      state = state.copyWith(docType: choice);

  void onContinue(BuildContext context) =>
      pushNamed(context, KycStep2TakePhotoIntroPage.routeName);
}
