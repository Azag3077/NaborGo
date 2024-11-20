import 'package:country_state_city/models/models.dart';
import 'package:country_state_city/utils/city_utils.dart';
import 'package:country_state_city/utils/state_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/extensions/string.dart';
import '../services/models/service.dart';
import '../services/models/user.dart';
import '../services/service.dart';
import 'enums.dart';

final apiServiceProvider = Provider<ApiServices>((_) => ApiServices());

final userProfileProvider = StateProvider<UserProfile?>((_) => null);

final servicesFutureProvider = FutureProvider<ServicesModel>(
    (ref) async => await ref.read(apiServiceProvider).services.getServices());

final statesFutureProvider =
    FutureProvider<List<State>>((_) async => await getStatesOfCountry('NG'));

final citiesFutureProvider = FutureProvider<List<City>>((ref) async {
  final state = ref.watch(selectedStateProvider);
  if (state == null) return List.empty();
  return await getStateCities(state.countryCode, state.isoCode);
});

final selectedStateProvider = StateProvider<State?>((_) => null);

final selectedCityProvider = StateProvider.autoDispose<City?>((_) => null);

final documentTypeFutureProvider = FutureProvider<List<String>>(
    (_) => DocumentType.values.map((e) => e.name.camelCaseToWords).toList());
