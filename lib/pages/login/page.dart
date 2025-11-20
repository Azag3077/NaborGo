import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../components/text.dart';
import '../../components/text_fields.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../data/enums.dart';
import '../../utils/validators.dart';
import 'provider.dart';
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  static const String routeName = 'login';

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final bool enableShimmer = false;

  late final AnimationController _pulseController;
  late final Animation<double> _pulse;
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();

    final notifier = ref.read(loginNotifierProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) notifier.initState(context);
    });

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    if (enableShimmer) _shimmerController.repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  Widget _communityStrip() {
    final double size = 22.0.r;
    final double overlap = 10.0.r;
    final List<_AvatarConfig> avatars = <_AvatarConfig>[
      const _AvatarConfig(type: _ActorType.neighbor, bg: Color(0xFFE7F0FF)),
      const _AvatarConfig(type: _ActorType.vendor, bg: Color(0xFFFFF5E7)),
      const _AvatarConfig(type: _ActorType.neighbor, bg: Color(0xFFEFFAF2)),
      const _AvatarConfig(type: _ActorType.vendor, bg: Color(0xFFF5ECFF)),
    ];

    final double width = size + (avatars.length - 1) * (size - overlap);

    return SizedBox(
      width: width,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: List<Widget>.generate(avatars.length, (int i) {
          final _AvatarConfig cfg = avatars[i];
          return Positioned(
            left: i * (size - overlap),
            child: _avatarBubble(size: size, config: cfg),
          );
        }),
      ),
    );
  }

  Widget _vendorGlyph() {
    return SvgPicture.asset(
      Work4MeSvgAssets.suitcase,
      width: 16.0.r,
      height: 16.0.r,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(epicBlue.withValues(alpha: 0.95), BlendMode.srcIn),
    );
  }

  Widget _avatarBubble({required double size, required _AvatarConfig config}) {
    final double badgeSize = 10.0.r;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: config.bg,
        shape: BoxShape.circle,
        border: config.type == _ActorType.vendor
            ? Border.all(color: epicBlue.withValues(alpha: 0.75), width: 1.1)
            : null,
      ),
      child: Stack(
        children: <Widget>[
          Center(
            child: config.type == _ActorType.vendor
                ? _vendorGlyph()
                : Icon(Icons.person, size: 13.0.r, color: const Color(0xFF455A64)),
          ),
          if (config.type == _ActorType.vendor)
            Positioned(
              right: 0,
              bottom: 0,
              child: ScaleTransition(
                scale: _pulse,
                child: Container(
                  width: badgeSize,
                  height: badgeSize,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    margin: EdgeInsets.all(1.0.r),
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        Work4MeSvgAssets.greenCheckbox,
                        width: 7.0.r,
                        height: 7.0.r,
                        fit: BoxFit.contain,
                        colorFilter:
                            const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _orDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.0.h),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Container(
              height: 1.5.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    const Color(0xFFE5E7EB),
                  ],
                ),
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16.0.w),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: const Color(0xFFE5E7EB),
                width: 1.w,
              ),
            ),
            child: Text(
              'OR',
              style: TextStyle(
                fontSize: 12.0.sp,
                color: const Color(0xFF6B7280),
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1.5.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFE5E7EB),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _socialRowButton({
    required String text,
    required String asset,
    required bool isLoading,
    required VoidCallback onTap,
    // show an inline spinner inside the button instead of using the
    // blocking modal. We only enable this for Facebook to avoid double
    // spinners from the native Facebook flow.
    bool useInlineLoading = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.0.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(14.0.r),
          child: Container(
            height: 56.0.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.0.r),
              border: Border.all(
                color: const Color(0xFFE5E7EB),
                width: 1.5.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: useInlineLoading && isLoading
                        ? SizedBox(
                            width: 20.0.w,
                            height: 20.0.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(epicBlue),
                            ),
                          )
                        : Image.asset(
                            asset,
                            width: 20.0.w,
                            height: 20.0.w,
                            fit: BoxFit.contain,
                          ),
                  ),
                ),
                Center(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 15.0.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F2937),
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // —————————————————————————————————————————————————————————————
  // Build (Sliver layout)
  // —————————————————————————————————————————————————————————————
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginNotifierProvider);
    final notifier = ref.read(loginNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text(Work4MeText.loginTitle),
      ),
      // Let scaffold move content for keyboard; we'll also use slivers.
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: CustomScrollView(
          // Non-scroll normally; will allow scroll when keyboard reduces space
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: <Widget>[
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.0.w, 10.0.h, 16.0.w, 0),
                child: _buildHeaderCard(),
              ),
            ),
            // Form
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.0.w, 10.0.h, 16.0.w, 0),
                child: _buildFormCard(state, notifier),
              ),
            ),
            // Bottom actions that stick at the bottom unless space is tight
            SliverFillRemaining(
              hasScrollBody: false, // <— key: fills viewport; no scroll if fits
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.0.w, 10.0.h, 16.0.w, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _bottomActions(notifier),
                    SizedBox(height: 8.0.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // Footer (in separate file) — reduce font size there per your note
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }

  Widget _buildHeaderCard() => Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.0.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.0.r),
          border: Border.all(color: const Color(0xFFEFF1F4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                _communityStrip(),
                10.0.horizontalSpace,
                Flexible(
                  fit: FlexFit.tight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Welcome back! 👋',
                        style: TextStyle(
                          fontSize: 16.0.spMin,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF111827),
                          height: 1.15,
                        ),
                      ),
                      2.0.verticalSpace,
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Request trusted services, get help from neighbors, or offer your services',
                              style: TextStyle(
                                fontSize: 11.0.spMin,
                                color: const Color(0xFF6B7280),
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          6.0.horizontalSpace,
                          Icon(
                            Icons.verified,
                            color: Colors.green.shade600,
                            size: 15.0.spMin,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildFormCard(state, notifier) => Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(12.0.w, 12.0.h, 12.0.w, 10.0.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.0.r),
          border: Border.all(color: const Color(0xFFEFF1F4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: <Widget>[
            Form(
              key: notifier.formKey,
              child: AutofillGroup(
                child: Column(
                  children: <Widget>[
                    CustomTextFormField(
                      label: Work4MeText.emailOrPhoneNumber,
                      hintText: Work4MeText.emailOrPhoneNumber,
                      controller: notifier.nameController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const <String>[AutofillHints.email],
                      validator: (_) => Validator.validateEmailOrPhoneNumber(
                        notifier.nameController.text,
                      ),
                      margin: EdgeInsets.only(bottom: 8.0.h),
                    ),
                    CustomTextFormField(
                      label: Work4MeText.password,
                      hintText: Work4MeText.passwordHint,
                      controller: notifier.passwordController,
                      validator: (_) => Validator.validateLoginPassword(
                        notifier.passwordController.text,
                      ),
                      obscureText: state.passwordObscureText,
                      autofillHints: const <String>[AutofillHints.password],
                      suffixIcon: IconButton(
                        onPressed: notifier.toggleObscureText,
                        icon: SvgPicture.asset(
                          state.passwordObscureText
                              ? Work4MeSvgAssets.eyeSlash
                              : Work4MeSvgAssets.eye,
                        ),
                      ),
                      margin: EdgeInsets.zero,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => notifier.onForgotPassword(context),
                        style: TextButton.styleFrom(
                          minimumSize: Size.zero,
                          padding: EdgeInsets.only(top: 6.0.h),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Forgot Password?',
                          style: TextStyle(
                            fontSize: 12.0.spMin,
                            fontWeight: FontWeight.w700,
                            color: epicBlue,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            6.0.verticalSpace,
            Container(
              height: 50.0.h,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: state.isLoading || state.disableActionButton
                      ? [
                          epicBlue.withValues(alpha: 0.4),
                          epicBlue.withValues(alpha: 0.4),
                        ]
                      : [
                          const Color(0xFF066DD1),
                          const Color(0xFF0B5AB8),
                        ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(14.0.r),
                boxShadow: state.isLoading || state.disableActionButton
                    ? null
                    : [
                        BoxShadow(
                          color: epicBlue.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: state.isLoading || state.disableActionButton
                      ? null
                      : () => notifier.onLogin(context),
                  borderRadius: BorderRadius.circular(14.0.r),
                  child: Center(
                    child: Text(
                      state.isLoading ? 'Signing you in…' : 'Log in',
                      style: TextStyle(
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _orDivider(),
            _socialRowButton(
              text: 'Continue with Google',
              asset: ImageAssetNames.google,
              isLoading: state.googleIsLoading,
              onTap: () => notifier.handleSignIn(context, AuthType.google),
              useInlineLoading: false,
            ),
            _socialRowButton(
              text: 'Continue with Facebook',
              asset: ImageAssetNames.facebook,
              isLoading: state.facebookIsLoading,
              onTap: () => notifier.handleSignIn(context, AuthType.facebook),
              useInlineLoading: false,
            ),
            if (Platform.isIOS)
              _socialRowButton(
                text: 'Continue with Apple',
                asset: ImageAssetNames.apple,
                isLoading: state.appleIsLoading,
                onTap: () => notifier.handleSignIn(context, AuthType.apple),
                useInlineLoading: false,
              ),
          ],
        ),
      );

  // Inline CTA (compact, avoids extra lines)
  Widget _bottomActions(notifier) => Text.rich(
        TextSpan(
          text: 'New to NaborGo? ',
          style: TextStyle(
            fontSize: 12.0.spMin,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF374151),
          ),
          children: <InlineSpan>[
            ClickableTextSpan(
              onTap: () => notifier.onSignUp(context, false),
              text: 'Create an account',
              style: TextStyle(
                fontSize: 12.0.spMin,
                fontWeight: FontWeight.w700,
                color: epicBlue,
              ),
            ),
            const TextSpan(text: ' · '),
            ClickableTextSpan(
              onTap: () => notifier.onSignUp(context, true),
              text: 'Continue as a guest',
              style: TextStyle(
                fontSize: 12.0.spMin,
                fontWeight: FontWeight.w700,
                color: epicBlue,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      );
}

// —————————————————————————————————————————————————————————————
// Helpers
// —————————————————————————————————————————————————————————————

enum _ActorType { neighbor, vendor }

class _AvatarConfig {
  const _AvatarConfig({required this.type, required this.bg});
  final _ActorType type;
  final Color bg;
}