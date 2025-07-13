import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/bottom_sheet_layout.dart';
import '../../../components/spinner.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/text_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../data/models/appointment.dart';
import '../../../data/network/api_services/documents.dart';
import '../../../pages/account/customer/page.dart';
import '../../../pages/kyc/page.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/dail_contact.dart';
import '../../../utils/toast.dart';
import '../../chat/chat_screen.dart';

class _State {
  _State({
    this.profileIsInComplete = true,
    this.openedAppointments = const {},
    this.appointments = const [],
  });

  final bool profileIsInComplete;
  final Set<int> openedAppointments;
  final List<Appointment> appointments;

  _State copyWith({
    bool? profileIsInComplete,
    Set<int>? openedAppointments,
    List<Appointment>? appointments,
  }) {
    return _State(
      profileIsInComplete: profileIsInComplete ?? this.profileIsInComplete,
      openedAppointments: openedAppointments ?? this.openedAppointments,
      appointments: appointments ?? this.appointments,
    );
  }
}

class HomeNotifier extends StateNotifier<_State> {
  HomeNotifier() : super(_State()) {
    _initState();
  }

  void _initState() {
    // TODO: check if user profile is incomplete
    Future.delayed(const Duration(seconds: 3)).whenComplete(() {
      final appointments = List.generate(10, (index) {
        return Appointment(
          id: 'id$index',
          userId: 'userId$index',
          username: Work4MeText.johnDoe,
          phoneNumber: '08143780745',
          profileImgUrl: Work4MeAssetsPath.johnDoe,
          dateTime: DateTime.now().toStr('dd-MM-yyyy'),
          location: Work4MeText.lekki,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      });
      state = state.copyWith(appointments: appointments);
    });
  }

  void onBellIcon(BuildContext context) {}

  Future<void> onUpdateProfile(BuildContext context) async {
    showSpinnerDialog(context);
    final response = await DocumentsService.getDocuments();

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showToast('An error occurred, please try again later.');
    }

    pushNamed(
      context,
      KycGetStartedPage.routeName,
      arguments: response.data,
    );
  }

  bool appointmentCardIsExpanded(int index) =>
      state.openedAppointments.contains(index);

  void onExpandAppointmentCard(int index) {
    if (appointmentCardIsExpanded(index)) {
      state.openedAppointments.removeWhere((i) => i == index);
      state = state.copyWith();
    } else {
      final set = {...state.openedAppointments, index};
      state = state.copyWith(openedAppointments: set);
    }
  }

  void onContact(BuildContext context, Appointment appointment) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Call ${appointment.username}',
          pryButtonText: Work4MeText.inAppCall,
          secButtonText: Work4MeText.dialNumber,
          onPryButton: () {},
          onSecButton: () {
            pop(context);
            dialContact(appointment.phoneNumber);
          },
        );
      },
    );
  }

  void onChat(BuildContext context, String userId) =>
      pushNamed(context, ChatScreen.routeName, arguments: userId);

  void onAccept(BuildContext context) {}

  void onCancel(BuildContext context) {}

  void onProfile(BuildContext context) =>
      pushNamed(context, CustomerAccountScreen.routeName);
}

final homeScreenNotifierProvider =
    StateNotifierProvider<HomeNotifier, _State>((_) => HomeNotifier());
