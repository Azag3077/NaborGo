import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final initialAppLinkProvider =
    FutureProvider<Uri?>((ref) => AppLinks().getInitialLink());

final appLinkStreamProvider =
    StreamProvider<Uri?>((ref) => AppLinks().uriLinkStream);
