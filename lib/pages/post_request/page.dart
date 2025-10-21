import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/picked_image_container.dart';
import '../../components/text_fields.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/animation.dart';
import '../../utils/validators.dart';
import '../vendor_profile/components/bottom_sheet.dart';
import '../vendor_profile/components/buttons.dart';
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
                          CustomTextFormField(
                            hintText: 'Ex. Need a ladder '
                                'for an hour. Who has one?',
                            validator: Validator.validateName,
                            controller: _titleController,
                            onChanged: notifier.updateTitle,
                            textCapitalization: TextCapitalization.sentences,
                            maxLength: 250,
                            maxLines: 4,
                            minLines: 1,
                          ),

                          2.0.verticalSpace,

                          // Description with icon
                          const _SectionTitle(
                            icon: Icons.sticky_note_2_outlined,
                            title: 'Add details (Optional)',
                          ),
                          8.0.verticalSpace,

                          IgnorePointer(
                            ignoring: state.isImproving,
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: <Widget>[
                                CustomTextFormField(
                                  hintText: 'Describe your request — '
                                      'your neighbors are ready to help',
                                  controller: _descriptionController,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  margin: EdgeInsets.zero,
                                  contentPadding: const EdgeInsets.fromLTRB(
                                      16.0, 4.0, 16.0, 24.0),
                                  onChanged: notifier.updateDescription,
                                  maxLength: 400,
                                  maxLines: 4,
                                ),
                                Positioned(
                                  right: 7.0.w,
                                  bottom: 15.5.w,
                                  child: state.isImproving
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 14.0,
                                            right: 4.0,
                                          ),
                                          child: SizedBox.square(
                                            dimension: 10.0.spMin,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 1.5.spMin,
                                            ),
                                          ),
                                        )
                                      : FilledButton.icon(
                                          onPressed: state.isImproving
                                              ? null
                                              : () => notifier.onImproveWithAI(
                                                  context,
                                                  _descriptionController),
                                          style: FilledButton.styleFrom(
                                            foregroundColor: epicBlue,
                                            backgroundColor: Color.alphaBlend(
                                                epicBlue.withAlpha(20),
                                                Colors.white),
                                            minimumSize: Size.zero,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 8.0.w,
                                              vertical: 4.0.h,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadiusDirectional
                                                      .circular(4.0),
                                            ),
                                            textStyle:
                                                TextStyle(fontSize: 12.0.spMin),
                                          ),
                                          icon: Icon(
                                            CupertinoIcons.wand_stars,
                                            color: Colors.amberAccent.shade700,
                                            size: 14.0.sp,
                                          ),
                                          label: const Text(
                                              'Tap to improve with AI'),
                                        ),
                                ),
                              ],
                            ),
                          ),

                          2.0.verticalSpace,

                          // Attachments with icon
                          const _SectionTitle(
                            icon: Icons.attach_file,
                            title: 'Attachments (Optional)',
                          ),
                          8.0.verticalSpace,
                          SelectionOutlinedButton<AttachMode>(
                            prefixIcon: const Icon(
                              Icons.attach_file,
                              color: Color(0XFF717171),
                            ),
                            hintText: 'Attach images',
                            itemBuilder: (item) {
                              return Row(
                                spacing: 8.0.w,
                                children: <Widget>[
                                  Icon(
                                    item.isCamera
                                        ? Icons.camera_alt_outlined
                                        : Icons.image_outlined,
                                    color: Colors.blueGrey.shade600,
                                  ),
                                  Flexible(
                                    child: Text(
                                      item.text,
                                      style: TextStyle(
                                        color: Colors.blueGrey.shade600,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                            items: AttachMode.values,
                            onSelected: (mode) {
                              if (mode.isCamera) {
                                return notifier.takePicture().ignore();
                              }
                              notifier.openFilePicker();
                            },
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
