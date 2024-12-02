import 'package:country_state_city/models/models.dart';
import 'package:country_state_city/utils/city_utils.dart';
import 'package:country_state_city/utils/state_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../core/extensions/string.dart';
import '../services/models/service.dart';
import '../services/models/user.dart';
import '../services/service.dart';
import 'enums.dart';
import 'geolocator_handler.dart';

final apiServiceProvider = FutureProvider<ApiServices>((ref) async {
  final apiServices = ApiServices();
  await apiServices.initialize();
  return apiServices;
});

final userProfileProvider = StateProvider<UserProfile?>((_) => null);

final positionStreamProvider =
    StreamProvider<Position?>((_) => GeolocatorHandler.getPositionStream());

final positionFutureProvider = FutureProvider<Position?>((ref) async =>
    ref.watch(positionStreamProvider).value ??
    await ref.watch(positionStreamProvider.future));

final servicesFutureProvider = FutureProvider<ServicesModel>((ref) async {
  final apiServices = await ref.read(apiServiceProvider.future);
  
  return await apiServices.services.getServices();
});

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
