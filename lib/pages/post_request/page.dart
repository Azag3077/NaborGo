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

    return SafeArea(
      child: PopScope<bool>(
        canPop: !state.hasChanged,
        onPopInvokedWithResult: (didPop, result) =>
            notifier.onPopInvokedWithResult(context, didPop, result),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                widget.id == null ? 'Post a request' : 'Update request',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 20.0.spMin,
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      children: <Widget>[
                        16.0.verticalSpace,
                        CustomTextFormField(
                          label: 'What help do you need today?',
                          hintText:
                              'Ex. Need a ladder for an hour. Who has one?',
                          validator: Validator.validateName,
                          controller: _titleController,
                          onChanged: notifier.updateTitle,
                          textCapitalization: TextCapitalization.sentences,
                          margin: EdgeInsets.zero,
                          maxLength: 250,
                          maxLines: 4,
                          minLines: 1,
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(0, 4.0.h, 8.0.w, 4.0.h),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${state.title.length}/250',
                              style: TextStyle(
                                fontSize: 16.0.spMin,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                        DescriptionTextField(
                          labelText: 'Add details (optional)',
                          hintText:
                              'Describe your request-your neighbors are ready to help',
                          controller: _descriptionController,
                          textCapitalization: TextCapitalization.sentences,
                          maxLength: 400,
                          length: state.description.length,
                          onChanged: notifier.updateDescription,
                        ),
                        SelectionOutlinedButton<AttachMode>(
                          prefixIcon: const Icon(
                            Icons.attach_file,
                            color: Color(0XFF717171),
                          ),
                          hintText: 'Attach images (Optional)',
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
              24.0.verticalSpace,
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: borderColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: EdgeInsets.fromLTRB(16.0.w, 12.0.h, 16.0.w, 16.0.h),
                child: AppButton.filled(
                  onPressed: !state.hasChanged || state.isEmpty
                      ? null
                      : () => notifier.onPostRequest(
                            context: context,
                            formKey: _formKey,
                            postId: widget.id,
                            title: _titleController.text.trim(),
                            description: _descriptionController.text.trim(),
                          ),
                  padding: EdgeInsets.symmetric(vertical: 14.0.h),
                  text:
                      widget.id == null ? 'Ask my neigbhors' : 'Update request',
                ),
              ).animateBaseButton(),
            ],
          ),
        ),
      ),
    );
  }
}
