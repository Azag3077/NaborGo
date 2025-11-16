import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/picked_image_container.dart';
import '../../components/text_field_with_improve_with_ai.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/animation.dart';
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
              SizedBox(height: 16.0.h),
              Padding(
                padding: EdgeInsets.fromLTRB(16.0.w, 0.0.w, 16.0.w, 8.0.w),
                child: Text(
                  widget.id == null ? 'Post a request' : 'Update request',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 20.0.spMin,
                  ),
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

                          // Title with icon
                          const _SectionTitle(
                            icon: Icons.help_outline,
                            title: 'What help do you need today?',
                          ),
                          8.0.verticalSpace,
                          TextFieldWithImproveWithAi(
                            type: ImproveType.customerPost,
                            hintText: 'Ex. Need a ladder '
                                'for an hour. Who has one?',
                            controller: _titleController,
                            validator: Validator.validateName,
                            onChanged: notifier.updateTitle,
                            maxLength: 250,
                            maxLines: 4,
                            minLines: 3,
                          ),

                          2.0.verticalSpace,

                          // Description with icon
                          const _SectionTitle(
                            icon: Icons.sticky_note_2_outlined,
                            title: 'Add details (Optional)',
                          ),
                          8.0.verticalSpace,

                          TextFieldWithImproveWithAi(
                            type: ImproveType.customerPost,
                            hintText: 'Describe your request — '
                                'your neighbors are ready to help',
                            controller: _descriptionController,
                            onChanged: notifier.updateDescription,
                            maxLength: 400,
                            maxLines: 4,
                          ),
                          2.0.verticalSpace,

                          // Attachments with icon
                          const _SectionTitle(
                            icon: Icons.attach_file,
                            title: 'Attachments (Optional)',
                          ),
                          8.0.verticalSpace,
                          InkWell(
                            onTap: () => _showAttachmentOptions(context, notifier),
                            borderRadius: BorderRadius.circular(12.0.r),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 14.0.h, horizontal: 16.0.w),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(12.0.r),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(10.0.sp),
                                    decoration: BoxDecoration(
                                      color: epicBlue.withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.attach_file,
                                      size: 22.0.sp,
                                      color: epicBlue,
                                    ),
                                  ),
                                  16.0.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      state.filePaths.isEmpty 
                                          ? 'Attach images' 
                                          : '${state.filePaths.length} image${state.filePaths.length > 1 ? 's' : ''} attached',
                                      style: TextStyle(
                                        fontSize: 15.0.spMin,
                                        fontWeight: FontWeight.w500,
                                        color: state.filePaths.isEmpty 
                                            ? Colors.grey.shade600 
                                            : Colors.black87,
                                      ),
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
                padding: EdgeInsets.fromLTRB(16.0.w, 10.0.h, 16.0.w, 16.0.h),
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 400.w,
                        minWidth: 280.w,
                      ),
                      child: Material(
                        elevation: 2,
                        borderRadius: BorderRadius.circular(40.0),
                        clipBehavior: Clip.antiAlias,
                        child: AppButton.filled(
                          /* onPressed: () {

                            showDialog(
                              context: context,
                              builder: (_) => EditServiceDescriptionDialog(
                                description: 'service.description',
                                onSave: (description) async => true,
                              ),
                            );
                            return;
                          }, */
                           onPressed: !state.hasChanged || state.isEmpty
                               ? null
                               : () => notifier.onPostRequest(
                                     context: context,
                                     formKey: _formKey,
                                     postId: widget.id,
                                     title: _titleController.text.trim(),
                                     description:
                                         _descriptionController.text.trim(),
                                   ),
                          padding: EdgeInsets.symmetric(
                            vertical: 18.0.h,
                            horizontal: 48.0.w,
                          ),
                          text: widget.id == null
                              ? 'Request Help'
                              : 'Update request',
                        ),
                      ),
                    ),
                  ),
                ),
              ).animateBaseButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 18.0.sp, color: Colors.blueGrey.shade700),
        6.0.horizontalSpace,
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.blueGrey.shade800,
            fontSize: 13.5.sp,
          ),
        ),
      ],
    );
  }
}
