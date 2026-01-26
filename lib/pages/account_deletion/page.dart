import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../constants/color_constants.dart';
import '../../data/network/dio_client.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';

class AccountDeletionPage extends ConsumerStatefulWidget {
  const AccountDeletionPage({super.key});

  static const routeName = 'account-deletion';

  @override
  ConsumerState<AccountDeletionPage> createState() =>
      _AccountDeletionPageState();
}

class _AccountDeletionPageState extends ConsumerState<AccountDeletionPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSubmitting = false;
  bool _confirmChecked = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill with user's email
    final user = ref.read(userProfileProvider);
    if (user?.email != null && user!.email!.isNotEmpty) {
      _emailController.text = user.email!;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProfileProvider);
    final isVendor = user?.roleNames.first.name.toLowerCase() == 'vendor';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delete My Account'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Warning Icon
                Center(
                  child: Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.delete_forever_rounded,
                      size: 64.sp,
                      color: Colors.red.shade600,
                    ),
                  ),
                ),
                SizedBox(height: 24.h),

                // Main message
                Text(
                  'We\'re sorry to see you go',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  'This action will permanently delete your NaborGo account and all associated data.',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24.h),

                // Warning banner
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_rounded,
                        color: Colors.red.shade600,
                        size: 24.sp,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'This action cannot be undone',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.red.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),

                // What will be deleted
                _buildInfoCard(
                  title: 'What will be deleted:',
                  items: [
                    'All your personal information will be permanently deleted',
                    if (isVendor) 'Your vendor profile and all services',
                    'All orders and transaction history',
                    'Your wallet balance and earnings history',
                    'All posts and community interactions',
                    'Saved addresses and preferences',
                  ],
                  color: Colors.red,
                  icon: Icons.delete_sweep,
                ),
                SizedBox(height: 16.h),

                // Before you delete
                _buildInfoCard(
                  title: 'Before You Delete Your Account:',
                  items: [
                    'Completed or cancelled all active service orders',
                    'Resolved any ongoing disputes',
                    'Settled all outstanding payments',
                    'Downloaded any important documents or receipts',
                  ],
                  color: Colors.orange,
                  icon: Icons.checklist_rounded,
                  subtitle:
                      'Account deletion will be rejected if you have active orders or unresolved disputes.',
                ),
                SizedBox(height: 24.h),

                // Email input
                Text(
                  'Enter Your Registered Email Address',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  readOnly: true,
                  enabled: false,
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email address is required';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email';
                    }
                    if (value != user?.email) {
                      return 'Email must match your registered email';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 8.h),
                Text(
                  'A confirmation link will be sent to your registered email address.',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 24.h),

                // Confirmation checkbox
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: _confirmChecked,
                        onChanged: _isSubmitting
                            ? null
                            : (value) {
                                setState(() {
                                  _confirmChecked = value ?? false;
                                });
                              },
                        activeColor: Colors.red,
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 12.h),
                          child: Text(
                            'I understand that this action is permanent and all my data will be deleted. I have resolved all active orders and disputes.',
                            style: TextStyle(
                              fontSize: 14.sp,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32.h),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _confirmChecked && !_isSubmitting
                        ? _submitDeletionRequest
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      disabledForegroundColor: Colors.grey.shade500,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: _isSubmitting
                        ? SizedBox(
                            height: 20.h,
                            width: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Request Account Deletion',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                SizedBox(height: 24.h),

                // How it works section
                _buildHowItWorksSection(),
                SizedBox(height: 24.h),

                // Alternative: Visit website
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Prefer to delete on website?',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _openWebsiteDeletionPage,
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Visit Website'),
                        style: TextButton.styleFrom(
                          foregroundColor: epicBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required List<String> items,
    required Color color,
    required IconData icon,
    String? subtitle,
  }) {
    // Use MaterialColor if available, otherwise fallback to base color
    final iconColor = color is MaterialColor ? color.shade700 : color;
    final titleColor = color is MaterialColor ? color.shade700 : color;
    final subtitleColor = color is MaterialColor ? color.shade600 : color;
    final bulletColor = color is MaterialColor ? color.shade600 : color;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            SizedBox(height: 8.h),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13.sp,
                color: subtitleColor,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          SizedBox(height: 12.h),
          ...items.map((item) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 6.h),
                      child: Icon(
                        Icons.circle,
                        size: 6.sp,
                        color: bulletColor,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey.shade700,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildHowItWorksSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: epicBlue, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'How the Process Works:',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: epicBlue,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ...[
            'Ensure all active orders and disputes are resolved',
            'Enter your registered email address and submit the form',
            'Check your email for a secure confirmation link (valid for 24 hours)',
            'Click the link to verify and confirm account deletion',
            'Your account and all associated data will be permanently deleted',
          ].asMap().entries.map((entry) {
            final index = entry.key;
            final text = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      color: epicBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _submitDeletionRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await DioClient.dio.post(
        '/users/me/account-deletion-request',
        data: {
          'email': _emailController.text.trim(),
        },
      );

      if (mounted) {
        if (response.statusCode == 200) {
          showSnackBar(
            'Account deletion request submitted successfully. Please check your email for confirmation link.',
            SnackBarType.success,
          );

          // Show success dialog
          _showSuccessDialog();
        }
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Failed to process request';

        // Parse error response
        if (e.toString().contains('active orders')) {
          errorMessage =
              'You have active orders. Please complete or cancel them before deleting your account.';
        } else if (e.toString().contains('disputes')) {
          errorMessage =
              'You have unresolved disputes. Please resolve them before deleting your account.';
        } else if (e.toString().contains('outstanding')) {
          errorMessage =
              'You have outstanding payments. Please settle them before deleting your account.';
        }

        showSnackBar(errorMessage, SnackBarType.error);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.mark_email_read, color: Colors.green, size: 28.sp),
            SizedBox(width: 12.w),
            const Text('Check Your Email'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'We\'ve sent a confirmation link to:',
              style: TextStyle(fontSize: 14.sp),
            ),
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                _emailController.text,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'Please check your inbox and click the confirmation link within 24 hours to complete the account deletion process.',
              style: TextStyle(fontSize: 14.sp, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to previous screen
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _openWebsiteDeletionPage() async {
    final url = Uri.parse('https://naborgo.com/delete-account');

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          showSnackBar('Could not open website', SnackBarType.error);
        }
      }
    } catch (e) {
      if (mounted) {
        showSnackBar('Error opening website', SnackBarType.error);
      }
    }
  }
}
