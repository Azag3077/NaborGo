import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api_services/models/user.dart';
import 'enums.dart';

final userTypeStateProvider = StateProvider<UserType?>((_) => null);

final userProfileProvider = StateProvider<UserProfile?>((_) => null);
