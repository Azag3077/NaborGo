import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/place_holders.dart';
import '../../../core/extensions/num.dart';
import '../../../core/extensions/string.dart';

Future<int> _getNetworkImageSizeInBytes(String imageUrl) async {
  if (imageUrl.isNotUrl) return await File(imageUrl).length();

  final dio = Dio();

  try {
    final response = await dio.head(imageUrl);

    final contentLength =
        response.headers.value(HttpHeaders.contentLengthHeader);

    if (contentLength != null) return int.parse(contentLength);

    // fallback: download full image
    final fullResponse = await dio.get<List<int>>(
      imageUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    return fullResponse.data?.length ?? 0;
  } catch (e) {
    return 0;
  }
}

final _fileHeaderFutureProvider = FutureProvider.family<int, String>(
    (_, url) => _getNetworkImageSizeInBytes(url));

class FileDetailsContainer extends StatelessWidget {
  const FileDetailsContainer({
    super.key,
    required this.image,
    required this.onRemoveImage,
  });

  final String image;
  final ValueChanged<String> onRemoveImage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.0.w,
        vertical: 6.0.h,
      ),
      margin: EdgeInsets.only(top: 12.0.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE7E7E7),
        borderRadius: BorderRadius.circular(8.0.r),
      ),
      child: Row(
        spacing: 8.0.w,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0.r),
            child: ImageLoader(
              image,
              width: 42.0.w,
              height: 42.0.w,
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
                    fontSize: 12.0.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1C1C1C),
                  ),
                ),
                Consumer(
                  builder: (_, ref, ___) {
                    final sizeAsyncValue =
                        ref.watch(_fileHeaderFutureProvider(image));

                    final style = TextStyle(
                      fontSize: 12.0.sp,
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
            onPressed: () => onRemoveImage(image),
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
