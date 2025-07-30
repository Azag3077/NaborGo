import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/text_fields.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/num.dart';
import '../wallet/provider.dart';
import 'provider.dart';

class SenMoneyPage extends ConsumerStatefulWidget {
  const SenMoneyPage({super.key});

  static const routeName = 'send-money';

  @override
  ConsumerState<SenMoneyPage> createState() => _SenMoneyPageState();
}

class _SenMoneyPageState extends ConsumerState<SenMoneyPage> {
  final _controller = TextEditingController();
  final _fieldKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final balance = ref.watch(walletPageProvider).value!.balance;
      _controller.text = balance.toPrice(dp: 2);
      ref.watch(senMoneyPageProvider.notifier).setAmount(balance);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(senMoneyPageProvider);
    final notifier = ref.watch(senMoneyPageProvider.notifier);
    final balance = ref.watch(walletPageProvider).value!.balance;

    const formater = NumberInputFormatter(prefix: '₦');

    return Scaffold(
      appBar: AppBar(title: const Text('Send to bank')),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.0.w),
          child: Column(
            children: <Widget>[
              Text(
                'How much?',
                style: TextStyle(
                  color: epicBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              12.0.verticalSpace,
              Form(
                key: _fieldKey,
                child: TextFormField(
                  controller: _controller,
                  onChanged: (value) =>
                      notifier.onTextFieldChanged(formater.original(value)),
                  keyboardType: TextInputType.number,
                  inputFormatters: const [formater],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 40.0.spMin,
                  ),
                  validator: (value) => notifier.validateAmount(
                      formater.original(value ?? ''), balance),
                  decoration: InputDecoration(
                    hintText: '₦0.00',
                    hintStyle: TextStyle(
                      color: const Color(0xFFBDBCBF),
                      fontWeight: FontWeight.bold,
                      fontSize: 40.0.spMin,
                    ),
                    contentPadding: EdgeInsets.zero,
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: epicBlue,
                        width: 2.5.w,
                      ),
                    ),
                  ),
                ),
              ),
              4.0.verticalSpace,
              Wrap(
                spacing: 8.0.w,
                children: <int>[10, 25, 50, 75, 100].map((value) {
                  final n = balance * (value / 100);
                  final amount = num.parse(n.toStringAsFixed(2));
                  final isSelected = amount == state;

                  return ActionChip(
                    label: Text('$value%'),
                    padding: EdgeInsets.zero,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : null,
                    ),
                    backgroundColor: isSelected ? epicBlue : null,
                    onPressed: () =>
                        notifier.onChipPressed(_controller, amount),
                  );
                }).toList(),
              ),
              100.0.verticalSpace,
              AppButton.filled(
                onPressed: () => notifier.onSetAmount(context, _fieldKey),
                text: 'Set amount',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
