import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/offer.dart';
import '../../data/network/api_services/customer_offer.dart';

final postAddressAndFilesFutureProvider =
    FutureProvider.family<PostAddressAndFiles, int>((_, postId) async =>
        await CustomerOfferController.getPostAddressAndFiles(postId));

final acceptedPostDetailsFutureProvider =
    FutureProvider.family<AcceptedPostDetails, int>((_, postId) async =>
        await CustomerOfferController.getAcceptedPostDetails(postId));
