import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/network_error_widget.dart';
import '../../components/scrollview.dart';
import 'components/tile.dart';
import 'provider.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(walletPageProvider);
    final notifier = ref.watch(walletPageProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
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
        data: (data) {
          if (data.data.isEmpty) return const EarningsEmptyPage();

          return PaginatedScrollView(
            totalCount: data.totalCount,
            onFetch: notifier.onFetch,
            onRefresh: notifier.onRefresh,
            data: data.data,
            padding: EdgeInsets.zero,
            itemBuilder: (BuildContext context, int index) {
              final txn = data.data.elementAt(index);

              return TransactionTile(
                onTap: () => notifier.onTnx(context, txn),
                name: txn.uniqueReference.split('-').last,
                subText: 'Job done.',
                amount: txn.amount,
                isIncome: txn.isCredit,
              );
            },
          );
        },
      ),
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
