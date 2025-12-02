import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../components/error_banner.dart';
import '../../components/network_error_widget.dart';
import '../../components/scrollview.dart';
import '../../constants/color_constants.dart';
import 'components/tile.dart';
import 'provider.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(walletPageProvider);
    final notifier = ref.watch(walletPageProvider.notifier);
    
    // Check if there's an error but we have cached data
    final hasErrorWithData = async.hasValue && notifier.lastError != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Earnings'),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      backgroundColor: const Color(0xFFF6F7FA),
      body: async.when(
        loading: () => const _EarningsLoadingShimmer(),
        error: (error, stackTrace) {
          return Column(
            children: [
              const ErrorBanner(),
              Expanded(
                child: NetworkErrorWidget(
                  error: error,
                  stackTrace: stackTrace,
                  actionCallback: () => notifier.onRetry(),
                ),
              ),
            ],
          );
        },
        data: (data) {
          if (data.data.isEmpty && !hasErrorWithData) return const EarningsEmptyPage();

          return Column(
            children: [
              if (hasErrorWithData)
                ErrorBanner(message: getErrorMessage(notifier.lastError)),
              Expanded(
                child: PaginatedScrollView(
                  totalCount: data.totalCount,
                  onFetch: notifier.onFetch,
                  onRefresh: notifier.onRefresh,
                  data: data.data,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  itemBuilder: (BuildContext context, int index) {
                    final txn = data.data.elementAt(index);

                    return TransactionTile(
                      onTap: () => notifier.onTnx(context, txn),
                      uniqueReference: txn.uniqueReference,
                      amount: txn.amount,
                      isIncome: txn.isCredit,
                      date: txn.date,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EarningsLoadingShimmer extends StatelessWidget {
  const _EarningsLoadingShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      itemCount: 10,
      separatorBuilder: (_, __) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
          ),
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 16.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      width: 120.w,
                      height: 12.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Container(
                width: 80.w,
                height: 20.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class EarningsEmptyPage extends StatelessWidget {
  const EarningsEmptyPage({super.key});

  @override
  Widget build(final BuildContext context) {
    // ScreenUtil is optional; widget still renders fine without initialization.
    // If you already use ScreenUtil, this will respect your device scaling.
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final primary = scheme.primary; // NaborGo primary
    final titleColor = scheme.onSurface; // High-contrast text
    final subtitleColor = scheme.onSurfaceVariant; // Muted text

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Illustration (wallet + coins) that matches brand color
            _WalletWithCoins(primary: primary),

            SizedBox(height: 24.h),

            // Title
            Text(
              'No earnings yet',
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: titleColor,
                fontSize: (textTheme.titleLarge?.fontSize ?? 22).sp,
              ),
            ),

            SizedBox(height: 8.h),

            // Subtitle
            Text(
              'You’ll see your earnings here after you complete an order.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: subtitleColor,
                height: 1.4,
                fontSize: (textTheme.bodyMedium?.fontSize ?? 16).sp,
              ),
            ),

            SizedBox(height: 148.h),
          ],
        ),
      ),
    );
  }
}

/// A simple, brand‑tinted illustration that doesn't require assets.
/// It draws a wallet in the app’s primary color, with two coins above it.
class _WalletWithCoins extends StatelessWidget {
  const _WalletWithCoins({required this.primary});

  final Color primary;

  @override
  Widget build(final BuildContext context) {
    const coinFill = Color(0xFFFFD166); // warm yellow for coins
    const coinStroke = Color(0xFFF9C74F);
    final walletBody = primary.withValues(alpha: .16);
    final walletFlap = primary.withValues(alpha: .28);
    final walletAccent = primary.withValues(alpha: .60);

    return Semantics(
      label: 'Wallet illustration',
      image: true,
      child: SizedBox(
        width: 200.w,
        height: 180.h,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            // Coins
            Positioned(
              top: 0,
              left: 40.w,
              child: _Coin(fill: coinFill, stroke: coinStroke, size: 44.w),
            ),
            Positioned(
              top: 16.h,
              right: 42.w,
              child: _Coin(fill: coinFill, stroke: coinStroke, size: 36.w),
            ),

            // Wallet
            Positioned(
              bottom: 0,
              child: _WalletShape(
                body: walletBody,
                flap: walletFlap,
                accent: walletAccent,
                outline: primary.withValues(alpha: 0.22),
                width: 160.w,
                height: 100.h,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Coin extends StatelessWidget {
  const _Coin({
    required this.fill,
    required this.stroke,
    required this.size,
  });

  final Color fill;
  final Color stroke;
  final double size;

  @override
  Widget build(final BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: stroke, width: size * 0.08),
      ),
      child: Center(
        child: Container(
          width: size * 0.36,
          height: size * 0.36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.8),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _WalletShape extends StatelessWidget {
  const _WalletShape({
    required this.body,
    required this.flap,
    required this.accent,
    required this.outline,
    required this.width,
    required this.height,
  });

  final Color body;
  final Color flap;
  final Color accent;
  final Color outline;
  final double width;
  final double height;

  @override
  Widget build(final BuildContext context) {
    final double radius = 18.r;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: <Widget>[
          // Body
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: body,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: outline, width: 1.2),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
            ),
          ),
          // Flap
          Positioned(
            top: 10.h,
            left: 26.w,
            right: 26.w,
            child: Container(
              height: height * 0.26,
              decoration: BoxDecoration(
                color: flap,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(radius),
                  topRight: Radius.circular(radius * 0.8),
                  bottomLeft: Radius.circular(radius * 0.3),
                  bottomRight: Radius.circular(radius * 0.3),
                ),
              ),
            ),
          ),
          // Strap
          Positioned(
            right: 18.w,
            top: height * 0.42,
            child: Container(
              width: width * 0.26,
              height: height * 0.28,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(radius * 0.7),
              ),
              child: Center(
                child: Container(
                  width: width * 0.08,
                  height: width * 0.08,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
