import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../components/network_error_widget.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/num.dart';
import 'components/painter.dart';
import 'components/tile.dart';
import 'provider.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(walletPageProvider);
    final notifier = ref.watch(walletPageProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Wallet')),
      backgroundColor: Colors.white,
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) {
          return NetworkErrorWidget(
            error: error,
            stackTrace: stackTrace,
            actionCallback: () => ref.refresh(walletPageProvider),
          );
        },
        data: (wallet) {
          wallet.transactions.data.last.amount;
          return Column(
            children: <Widget>[
              SizedBox(height: 8.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: SizedBox(
                  width: double.infinity,
                  child: CustomPaint(
                    painter: WalletCardPainter(
                      borderRadius: 40.0.r,
                      bgColor: epicBlue,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(30.w),
                      child: Column(
                        children: <Widget>[
                          Text(
                            'Available Balance',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 14.sp,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            wallet.balance.toPrice(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE7EDFF),
                  foregroundColor: const Color(0xFF3165FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  padding:
                      EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                ),
                onPressed: () => notifier.onTransfer(context, false),
                icon: const Icon(Icons.send),
                label: Text(
                  'Send to bank',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Last Transaction',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                      ),
                    ),
                    Text(
                      'View All',
                      style: GoogleFonts.poppins(
                        color: Colors.blue,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref.refresh(walletPageProvider.future),
                  child: ListView.builder(
                    itemCount: wallet.transactions.data.length,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    itemBuilder: (BuildContext context, int index) {
                      final txn = wallet.transactions.data.elementAt(index);
                  
                      return TransactionTile(
                        onTap: () => notifier.onTnx(context, txn),
                        name: txn.uniqueReference.split('-').last,
                        subText: 'Job done.',
                        amount: txn.amount,
                        isIncome: txn.isCredit,
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
