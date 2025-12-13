import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/picked_image_container.dart';
import '../../components/text_field_with_improve_with_ai.dart';
import '../../constants/color_constants.dart';
import '../../utils/validators.dart';
import 'provider.dart';

class PostRequestPage extends ConsumerStatefulWidget {
  const PostRequestPage({
    super.key,
    this.id,
    this.title = '',
    this.content = '',
    this.fileUris = const [],
  });

  final int? id;
  final String title;
  final String content;
  final List<String> fileUris;

  @override
  ConsumerState<PostRequestPage> createState() => _PostRequestPageState();
}

class _PostRequestPageState extends ConsumerState<PostRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _titleController.text = widget.title;
      _descriptionController.text = widget.content;
      final notifier = ref.read(postRequestPageProvider.notifier);
      notifier.addImages(widget.fileUris);

      _titleController.addListener(_controllerListener);
      _descriptionController.addListener(_controllerListener);
      _controllerListener();
    });
  }

  @override
  void dispose() {
    _titleController.removeListener(_controllerListener);
    _descriptionController.removeListener(_controllerListener);
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _controllerListener() {
    final notifier = ref.read(postRequestPageProvider.notifier);

    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final hasChanged = title != widget.title || description != widget.content;

    notifier.updateIsEmpty(title.isEmpty);
    notifier.updateHasChanged(hasChanged);
  }

  void _showAttachmentOptions(BuildContext context, dynamic notifier) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0.r)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 24.0.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Add Attachment',
              style: TextStyle(
                fontSize: 18.0.spMin,
                fontWeight: FontWeight.w600,
              ),
            ),
            24.0.verticalSpace,
            _buildOptionTile(
              context: context,
              icon: Icons.camera_alt_outlined,
              title: 'Take a Photo',
              subtitle: 'Open camera',
              onTap: () {
                Navigator.pop(context);
                notifier.takePicture().ignore();
              },
            ),
            12.0.verticalSpace,
            _buildOptionTile(
              context: context,
              icon: Icons.image_outlined,
              title: 'Choose from Gallery',
              subtitle: 'Select existing photos',
              onTap: () {
                Navigator.pop(context);
                notifier.openFilePicker();
              },
            ),
            24.0.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0.r),
      child: Container(
        padding: EdgeInsets.all(16.0.sp),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12.0.r),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.0.sp),
              decoration: BoxDecoration(
                color: epicBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.0.r),
              ),
              child: Icon(icon, size: 24.0.sp, color: epicBlue),
            ),
            16.0.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.0.spMin,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  4.0.verticalSpace,
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13.0.spMin,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.0.sp,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(postRequestPageProvider);
    final notifier = ref.read(postRequestPageProvider.notifier);
    const surfaceVariant = Color(0xFFF7F8FA);
    const surface = Colors.white;

    return SafeArea(
      child: PopScope<bool>(
        canPop: !state.hasChanged,
        onPopInvokedWithResult: (didPop, result) =>
            notifier.onPopInvokedWithResult(context, didPop, result),
        child: Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: BoxDecoration(
            color: surfaceVariant,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0.r),
              topRight: Radius.circular(20.0.r),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 18.0.h, horizontal: 16.0.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15.0.r),
                    topRight: Radius.circular(15.0.r),
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.all(10.sp),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [epicBlue, epicBlue.withValues(alpha: 0.8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12.r),
                            boxShadow: [
                              BoxShadow(
                                color: epicBlue.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Icon(
                            widget.id == null ? Icons.people_rounded : Icons.edit_rounded,
                            color: Colors.white,
                            size: 24.sp,
                          ),
                        ),
                        12.0.horizontalSpace,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.id == null ? 'Ask Your Neighbors' : 'Update Your Request',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 20.0.spMin,
                                color: Colors.black87,
                                letterSpacing: -0.3,
                              ),
                            ),
                            2.0.verticalSpace,
                            Text(
                              widget.id == null 
                                  ? 'Your community is ready to help'
                                  : 'Edit your request details',
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 13.0.spMin,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Flexible(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 16.0.w),
                  padding: EdgeInsets.fromLTRB(12.0.w, 12.0.h, 12.0.w, 12.0.h),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(16.0.r),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .03),
                        blurRadius: 12.0,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          16.0.verticalSpace,
                          TextFieldWithImproveWithAi(
                            type: ImproveType.customerPost,
                            labelIcon: Icons.waving_hand_rounded,
                            hintText: '🪜 Need a ladder? 🔧 Looking for a tool? Just ask!',
                            controller: _titleController,
                            validator: Validator.validateName,
                            onChanged: notifier.updateTitle,
                            maxLength: 250,
                            maxLines: 4,
                            minLines: 3,
                          ),

                          16.0.verticalSpace,

                          if (_descriptionController.text.isNotEmpty || state.showOptionalField) ...[
                            Stack(
                              children: [
                                TextFieldWithImproveWithAi(
                                  type: ImproveType.customerPost,
                                  labelIcon: Icons.chat_bubble_outline_rounded,
                                  hintText: 'Add more details',
                                  controller: _descriptionController,
                                  onChanged: notifier.updateDescription,
                                  maxLength: 400,
                                  maxLines: 3,
                                ),
                                if (_descriptionController.text.isEmpty)
                                  Positioned(
                                    top: 8.h,
                                    right: 8.w,
                                    child: Material(
                                      color: Colors.white.withOpacity(0.9),
                                      borderRadius: BorderRadius.circular(20.r),
                                      child: InkWell(
                                        onTap: () => notifier.toggleOptionalField(),
                                        borderRadius: BorderRadius.circular(20.r),
                                        child: Padding(
                                          padding: EdgeInsets.all(6.sp),
                                          child: Icon(
                                            Icons.close_rounded,
                                            size: 16.sp,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            2.0.verticalSpace,
                          ] else ...[
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => notifier.toggleOptionalField(),
                                borderRadius: BorderRadius.circular(14.r),
                                child: Ink(
                                  padding: EdgeInsets.all(16.sp),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        epicBlue.withValues(alpha: 0.04),
                                        epicBlue.withValues(alpha: 0.08),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    border: Border.all(
                                      color: epicBlue.withValues(alpha: 0.15),
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(14.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: epicBlue.withValues(alpha: 0.05),
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: EdgeInsets.all(10.sp),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.white,
                                              epicBlue.withValues(alpha: 0.1),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(10.r),
                                          border: Border.all(
                                            color: epicBlue.withValues(alpha: 0.15),
                                            width: 1,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.edit_note_rounded,
                                          size: 22.sp,
                                          color: epicBlue,
                                        ),
                                      ),
                                      14.0.horizontalSpace,
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Want to add more?',
                                              style: TextStyle(
                                                fontSize: 15.0.spMin,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.black87,
                                                letterSpacing: -0.2,
                                              ),
                                            ),
                                            3.0.verticalSpace,
                                            Text(
                                              'Share extra details to help neighbors respond better',
                                              style: TextStyle(
                                                fontSize: 12.5.spMin,
                                                fontWeight: FontWeight.w400,
                                                color: Colors.grey.shade600,
                                                height: 1.3,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      8.0.horizontalSpace,
                                      Container(
                                        padding: EdgeInsets.all(6.sp),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.8),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 16.sp,
                                          color: epicBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            2.0.verticalSpace,
                          ],

                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _showAttachmentOptions(context, notifier),
                              borderRadius: BorderRadius.circular(12.0.r),
                              child: Ink(
                                padding: EdgeInsets.symmetric(vertical: 12.0.h, horizontal: 14.0.w),
                                decoration: BoxDecoration(
                                  color: state.filePaths.isEmpty 
                                      ? Colors.grey.shade50
                                      : epicBlue.withValues(alpha: 0.05),
                                  border: Border.all(
                                    color: state.filePaths.isEmpty 
                                        ? Colors.grey.shade300 
                                        : epicBlue.withValues(alpha: 0.3),
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(12.0.r),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(8.0.sp),
                                      decoration: BoxDecoration(
                                        color: state.filePaths.isEmpty
                                            ? Colors.grey.shade200
                                            : epicBlue.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(8.0.r),
                                      ),
                                      child: Icon(
                                        state.filePaths.isEmpty 
                                            ? Icons.add_photo_alternate_outlined 
                                            : Icons.check_circle_rounded,
                                        size: 20.0.sp,
                                        color: state.filePaths.isEmpty 
                                            ? Colors.grey.shade600 
                                            : epicBlue,
                                      ),
                                    ),
                                    12.0.horizontalSpace,
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            state.filePaths.isEmpty 
                                                ? 'Add images' 
                                                : '${state.filePaths.length} image${state.filePaths.length > 1 ? 's' : ''} attached',
                                            style: TextStyle(
                                              fontSize: 14.0.spMin,
                                              fontWeight: FontWeight.w600,
                                              color: state.filePaths.isEmpty 
                                                  ? Colors.grey.shade700 
                                                  : Colors.black87,
                                            ),
                                          ),
                                          if (state.filePaths.isEmpty) ...[
                                            1.0.verticalSpace,
                                            Text(
                                              'Tap to add photos',
                                              style: TextStyle(
                                                fontSize: 11.5.spMin,
                                                color: Colors.grey.shade500,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 14.0.sp,
                                      color: state.filePaths.isEmpty 
                                          ? Colors.grey.shade400 
                                          : epicBlue.withValues(alpha: 0.7),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          ...state.filePaths.map((path) {
                            return FileDetailsContainer(
                              image: path,
                              onRemoveImage: (img) => notifier.removeImage(img),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              12.0.verticalSpace,
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(16.0.w, 8.0.h, 16.0.w, 12.0.h),
                child: SafeArea(
                  top: false,
                  child: InkWell(
                    onTap: (!state.hasChanged || state.isEmpty)
                        ? () {}
                        : () => notifier.onPostRequest(
                              context: context,
                              formKey: _formKey,
                              postId: widget.id,
                              title: _titleController.text.trim(),
                              description:
                                  _descriptionController.text.trim(),
                            ),
                    borderRadius: BorderRadius.circular(30.0.r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(vertical: 16.0.h),
                      decoration: BoxDecoration(
                        gradient: (!state.hasChanged || state.isEmpty)
                            ? null
                            : LinearGradient(
                                colors: [epicBlue, const Color(0xFF0B5AB8)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                        color: (!state.hasChanged || state.isEmpty)
                            ? Colors.grey.shade300
                            : null,
                        borderRadius: BorderRadius.circular(30.0.r),
                        boxShadow: (!state.hasChanged || state.isEmpty)
                            ? null
                            : [
                                BoxShadow(
                                  color: epicBlue.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.id == null
                                ? 'Ask Neighbors for Help'
                                : 'Update Request',
                            style: TextStyle(
                              color: (!state.hasChanged || state.isEmpty)
                                  ? Colors.grey.shade500
                                  : Colors.white,
                              fontSize: 16.0.spMin,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          8.0.horizontalSpace,
                          Icon(
                            widget.id == null
                                ? Icons.waving_hand_rounded
                                : Icons.check_circle_outline_rounded,
                            color: (!state.hasChanged || state.isEmpty)
                                ? Colors.grey.shade500
                                : Colors.white,
                            size: 20.0.sp,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
