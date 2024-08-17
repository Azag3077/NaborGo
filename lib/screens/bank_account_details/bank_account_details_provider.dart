import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/list_view.dart';
import '../../components/spinner.dart';
import '../../routers/router.dart';

Future<List<String>> fetchNigeriaBanks() async {
  await Future.delayed(const Duration(seconds: 2));
  return List.generate(30, (index) => 'Bank ${index + 1}');
}

final _banksFutureProvider =
    FutureProvider<List<String>>((_) => fetchNigeriaBanks());

class _State {
  _State({this.bankName});

  final String? bankName;

  _State copyWith({String? bankName}) =>
      _State(bankName: bankName ?? this.bankName);
}

class BankAccountDetailsProviderNotifier extends StateNotifier<_State> {
  BankAccountDetailsProviderNotifier() : super(_State()) {
    _initState();
  }

  final formKey = GlobalKey<FormState>();
  final bvnController = TextEditingController();
  final accountNumberController = TextEditingController();
  final accountNameController = TextEditingController();

  void _initState() {
    // TODO: Fetch and update controllers
  }

  @override
  void dispose() {
    bvnController.dispose();
    accountNumberController.dispose();
    accountNameController.dispose();
    super.dispose();
  }

  Future<void> onBankName(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      elevation: 0,
      isScrollControlled: true,
      builder: (_) {
        return ListViewBottomSheet<String>(
          title: 'Select Bank',
          itemsAsyncValue: _banksFutureProvider,
          initialValue: state.bankName,
          onSelected: (bankName) => state = state.copyWith(bankName: bankName),
        );
      },
    );
  }

  Future<void> onSave(BuildContext context) async {
    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }

    showSpinnerDialog(context, canPop: false);
    await Future.delayed(const Duration(seconds: 2));

    if (context.mounted) {
      pop(context);
    }
  }
}

final bankAccountDetailsNotifierProvider =
    StateNotifierProvider<BankAccountDetailsProviderNotifier, _State>(
        (_) => BankAccountDetailsProviderNotifier());
