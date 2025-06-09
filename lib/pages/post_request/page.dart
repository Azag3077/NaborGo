import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/picked_image_container.dart';
import '../../components/text_fields.dart';
import '../../constants/color_constants.dart';
import '../../utils/validators.dart';
import 'provider.dart';

class PostRequestPageArgs {
  const PostRequestPageArgs({
    required this.id,
    required this.title,
    required this.content,
    required this.fileUris,
  });

  final int id;
  final String title;
  final String? content;
  final List<String> fileUris;
}

class PostRequestPage extends ConsumerStatefulWidget {
  const PostRequestPage(this.pageArgs, {super.key});

  final PostRequestPageArgs? pageArgs;

  static const routeName = 'post-request';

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
      _titleController.text = widget.pageArgs?.title ?? '';
      _descriptionController.text = widget.pageArgs?.content ?? '';
      final notifier = ref.read(postRequestPageProvider.notifier);
      notifier.addImages(widget.pageArgs?.fileUris);

      _titleController.addListener(_controllerListener);
      _descriptionController.addListener(_controllerListener);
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

    final prevTitle = (widget.pageArgs?.title ?? '');
    final prevDescription = (widget.pageArgs?.content ?? '');

    final hasChanged = title != prevTitle || description != prevDescription;

    notifier.updateIsEmpty(title.isEmpty);
    notifier.updateHasChanged(hasChanged);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(postRequestPageProvider);
    final notifier = ref.read(postRequestPageProvider.notifier);

    return PopScope<bool>(
      canPop: !state.hasChanged,
      onPopInvokedWithResult: (didPop, result) =>
          notifier.onPopInvokedWithResult(context, didPop, result),
      child: Scaffold(
        appBar: AppBar(
          elevation: 1,
          surfaceTintColor: Colors.transparent,
          title: Text(
              widget.pageArgs == null ? 'Post a request' : 'Update request'),
          shadowColor: Colors.black.withValues(alpha: .4),
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16.0.w,
              vertical: 8.0.h,
            ),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        children: <Widget>[
                          16.0.verticalSpace,
                          CustomTextFormField(
                            label: 'Request Title',
                            hintText: 'What do you need?',
                            validator: Validator.validateName,
                            controller: _titleController,
                            textCapitalization: TextCapitalization.sentences,
                            margin: EdgeInsets.zero,
                            maxLength: 250,
                            maxLines: 4,
                            minLines: 1,
                          ),
                          Padding(
                            padding:
                                EdgeInsets.fromLTRB(0, 4.0.h, 8.0.w, 4.0.h),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                '${_titleController.text.length}/250',
                                style: TextStyle(
                                  fontSize: 12.0.sp,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                          DescriptionTextField(
                            labelText: 'Additional note (optional)',
                            hintText: 'Describe what you need',
                            controller: _descriptionController,
                            textCapitalization: TextCapitalization.sentences,
                            maxLength: 400,
                            onAttachment: notifier.openFilePicker,
                            onCamera: notifier.takePicture,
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
                12.verticalSpace,
                FilledButton(
                  onPressed: !state.hasChanged || state.isEmpty
                      ? null
                      : () => notifier.onPostRequest(
                            context: context,
                            formKey: _formKey,
                            postId: widget.pageArgs?.id,
                            title: _titleController.text.trim(),
                            description: _descriptionController.text.trim(),
                          ),
                  style: FilledButton.styleFrom(
                    minimumSize: Size(120.0.w, 40.0.h),
                    backgroundColor: epicBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.0.r),
                    ),
                  ),
                  child: Text(
                    '${widget.pageArgs == null ? 'Post' : 'Update'} request',
                  ),
                ),
                12.verticalSpace,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
