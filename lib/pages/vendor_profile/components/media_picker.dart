import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/image.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/num.dart';
import '../../../core/extensions/num_duration.dart';
import 'media_picker/provider.dart';

class MediaPickerButton extends ConsumerStatefulWidget {
  const MediaPickerButton({
    super.key,
    required this.pickerId,
    this.child,
    this.offset,
    this.onChanged,
    this.maxLength = 6,
    this.displayImage = true,
    this.initialImages = const {},
  });

  final Widget? child;
  final Offset? offset;
  final String pickerId;
  final int maxLength;
  final bool displayImage;
  final Set<String> initialImages;
  final ValueChanged<Set<String>>? onChanged;

  @override
  ConsumerState<MediaPickerButton> createState() => _MediaPickerButtonState();
}

class _MediaPickerButtonState extends ConsumerState<MediaPickerButton> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(mediaPickerStateProvider(widget.pickerId).notifier);
      notifier.initialize(widget.initialImages, widget.maxLength);
    });
  }

  @override
  Widget build(BuildContext context) {
  final state = ref.watch(mediaPickerStateProvider(widget.pickerId));
  final notifier = ref.read(mediaPickerStateProvider(widget.pickerId).notifier);

  final filePaths = state.filePaths;
  final isOpened = state.isOpened;

    return PopupMenuButton<int>(
  onOpened: () => notifier.onOpened(),
  onCanceled: () => notifier.onCanceled(),
    offset: widget.offset ??
      Offset(
        0,
        -170.0.h -
          (filePaths.isEmpty ? 0 : 12.0.h) - // The divider height
          (filePaths.length *
            (42.0.w + // The image height
              12.0.h + // The top and bottom padding
              12.0.h // The gap between each button
            ))),
      position: PopupMenuPosition.under,
      color: Colors.white,
      itemBuilder: (BuildContext context) {
        return [
          (0, Icons.camera_alt_outlined, 'Take a picture'),
          (1, Icons.image_outlined, 'Upload form gallery'),
        ].map(
          (item) {
            final (key, icon, text) = item;
            return PopupMenuItem<int>(
              key: ValueKey<int>(key),
              onTap: () => notifier.onSelected(key, widget.onChanged),
              child: Row(
                spacing: 8.0.w,
                children: <Widget>[
                  Icon(
                    icon,
                    color: Colors.blueGrey.shade600,
                  ),
                  Flexible(
                    child: Text(
                      text,
                      style: TextStyle(
                        color: Colors.blueGrey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ).toList();
      },
            child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6.0.r),
          border: Border.all(
                    color: isOpened ? epicBlue : Colors.grey.shade300,
            width: 1.5.h,
          ),
        ),
        child: Column(
          spacing: 12.0.h,
          children: <Widget>[
            widget.child ??
                Row(
                  spacing: 8.0.w,
                  children: <Widget>[
                    const Icon(
                      Icons.attach_file,
                      color: Color(0xFF717171),
                    ),
                    Expanded(
                      child: Text(
                        'Attach images (Optional)',
                        style: TextStyle(
                          color: Colors.grey.shade800,
                          fontWeight: FontWeight.w400,
                          fontSize: 14.0.spMin,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    AnimatedRotation(
                      turns: isOpened ? 0.0 : .25,
                      duration: 300.ms,
                      child: Icon(
                        Icons.expand_less,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
            if (widget.displayImage) ...[
              if (filePaths.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 0.0.h),
                  child: Divider(
                    height: 0,
                    thickness: 1.2.h,
                    color: isOpened ? epicBlue : Colors.grey.shade300,
                  ),
                ),
              ...filePaths.map((path) {
                return _MediaDetailsContainer(
                  key: ValueKey(path),
                  image: path,
                  onTapImage: () => notifier.previewImage(context, path),
                  onRemoveImage: () {
                    // Update local picker state

                    notifier.removeImage(path);

                    // Compute updated set and notify parent if provided so
                    // the outer form can persist the change (and re-evaluate
                    // validation such as disabling Continue).
                    final updated = filePaths.where((p) => p != path).toSet();
                    if (widget.onChanged != null) widget.onChanged!(updated);
                  },
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

class _MediaDetailsContainer extends StatelessWidget {
  const _MediaDetailsContainer({
    super.key,
    required this.image,
    required this.onTapImage,
    required this.onRemoveImage,
  });

  final String image;
  final VoidCallback onTapImage;
  final VoidCallback onRemoveImage;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: onTapImage,
      color: const Color(0xFFE7E7E7),
      elevation: 0,
      highlightElevation: 0,
      padding: EdgeInsets.symmetric(
        horizontal: 8.0.w,
        vertical: 6.0.h,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0.r),
      ),
      child: Row(
        spacing: 8.0.w,
        children: <Widget>[
          Hero(
            tag: image,
            child: ImageLoader1(
              image,
              radius: 8.0.r,
              dimension: 42.0.w,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  image.split('/').last,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.0.spMin,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1C1C1C),
                  ),
                ),
                Consumer(
                  builder: (_, ref, ___) {
                    final sizeAsyncValue =
                        ref.watch(mediaHeaderFutureProvider(image));

                    final style = TextStyle(
                      fontSize: 12.0.spMin,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF8D8A90),
                    );

                    return sizeAsyncValue.when(
                      error: (_, __) => Text(
                        'Can\'t retrieve file size',
                        style: style,
                      ),
                      loading: () => Padding(
                        padding: EdgeInsets.only(top: 4.0.h),
                        child: const SizedBox.square(
                          dimension: 8.0,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.2,
                          ),
                        ),
                      ),
                      data: (size) {
                        return Text(
                          size.toReadableSize(),
                          style: style,
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemoveImage,
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.cancel_outlined),
          ),
        ],
      ),
    );
  }
}
