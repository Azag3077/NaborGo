import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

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
    this.preferredCameraDevice = CameraDevice.rear,
  });

  final Widget? child;
  final Offset? offset;
  final String pickerId;
  final int maxLength;
  final bool displayImage;
  final Set<String> initialImages;
  final ValueChanged<Set<String>>? onChanged;
  final CameraDevice preferredCameraDevice;

  @override
  ConsumerState<MediaPickerButton> createState() => _MediaPickerButtonState();
}

class _MediaPickerButtonState extends ConsumerState<MediaPickerButton> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(mediaPickerStateProvider(widget.pickerId).notifier);
      notifier.initialize(widget.initialImages, widget.maxLength, widget.preferredCameraDevice);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mediaPickerStateProvider(widget.pickerId));
    final notifier = ref.read(mediaPickerStateProvider(widget.pickerId).notifier);

    final filePaths = state.filePaths;

    return GestureDetector(
      onTap: () => _showMediaOptionsSheet(context, notifier),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.child != null) widget.child!,
          if (widget.displayImage && filePaths.isNotEmpty) ...[
            12.0.verticalSpace,
            _buildImagePreview(context, filePaths, notifier),
          ],
        ],
      ),
    );
  }

  void _showMediaOptionsSheet(BuildContext context, dynamic notifier) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0.r)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.0.h, horizontal: 16.0.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Media',
                style: TextStyle(
                  fontSize: 18.0.spMin,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              16.0.verticalSpace,
              _buildOptionTile(
                context: context,
                icon: Icons.camera_alt_outlined,
                title: 'Take a photo',
                subtitle: 'Use your camera',
                onTap: () {
                  Navigator.pop(context);
                  notifier.onSelected(0, widget.onChanged);
                },
              ),
              12.0.verticalSpace,
              _buildOptionTile(
                context: context,
                icon: Icons.image_outlined,
                title: 'Choose from gallery',
                subtitle: 'Select from your photos',
                onTap: () {
                  Navigator.pop(context);
                  notifier.onSelected(1, widget.onChanged);
                },
              ),
            ],
          ),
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
                color: epicBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 22.0.sp,
                color: epicBlue,
              ),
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
                      color: Colors.black87,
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

  Widget _buildImagePreview(
    BuildContext context,
    Set<String> filePaths,
    dynamic notifier,
  ) {
    return Wrap(
      spacing: 10.0.w,
      runSpacing: 10.0.h,
      children: filePaths.map((path) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.0.r),
              child: ImageLoader1(
                path,
                width: 80.0.w,
                height: 80.0.w,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: -6.0.h,
              right: -6.0.w,
              child: GestureDetector(
                onTap: () => notifier.removeImage(path, widget.onChanged),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.red.shade600,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.all(6.0.sp),
                  child: Icon(
                    Icons.close,
                    size: 16.0.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
