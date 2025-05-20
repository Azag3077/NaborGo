import 'dart:io';
import 'dart:math';

import 'package:extended_image/extended_image.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shimmer/shimmer.dart';

import '../constants/asset_path.dart';
import '../core/extensions/string.dart';
import 'image.dart';

class CustomCacheManager extends CacheManager {
  CustomCacheManager()
      : super(
          Config(
            'sevenDayCache',
            stalePeriod: const Duration(days: 10),
            maxNrOfCacheObjects: 100,
          ),
        );
}

class _ImagePlaceHolder extends StatelessWidget {
  _ImagePlaceHolder({this.baseColor})
      : _baseColor = baseColor ?? Colors.grey.shade200;
  final Color? baseColor;
  final Color _baseColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Shimmer.fromColors(
          baseColor: _baseColor,
          highlightColor: Colors.grey.shade50,
          child: Container(color: Colors.white),
        ),
        FittedBox(
          child: Padding(
            padding: EdgeInsets.all(12.0.sp),
            child: Icon(
              Icons.image,
              color: Colors.grey.shade300,
            ),
          ),
        ),
      ],
    );
  }
}

class ImageAzag extends StatelessWidget {
  const ImageAzag(
    this.url, {
    super.key,
    this.height,
    this.width,
    this.fit,
  });

  final String url;
  final double? height;
  final double? width;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    return ExtendedImage.network(
      url,
      width: width,
      height: height,
      cache: true,
      loadStateChanged: (ExtendedImageState state) {
        switch (state.extendedImageLoadState) {
          case LoadState.loading:
            return _ImagePlaceHolder();

          case LoadState.completed:
            return ExtendedRawImage(
              image: state.extendedImageInfo?.image,
              height: height,
              width: width,
              fit: fit,
            );
          case LoadState.failed:
            return GestureDetector(
              onTap: state.reLoadImage,
              child: Center(
                child: FittedBox(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      spacing: 8.0,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.error,
                          size: 30.0,
                          color: Colors.red.shade200,
                        ),
                        const Text(
                          'Failed to load image\nClick to reload',
                          textAlign: TextAlign.center,
                        )
                      ],
                    ),
                  ),
                ),
              ),
            );
        }
      },
    );
  }
}

class ImageLoader extends StatelessWidget {
  const ImageLoader(
    this.image, {
    super.key,
    this.height,
    this.width,
    this.fit,
    this.decoration,
    this.clipBehavior = Clip.none,
  });

  final String image;
  final double? height;
  final double? width;
  final BoxFit? fit;
  final Decoration? decoration;
  final Clip clipBehavior;

  String get _image {
    // return ImageAssetNames.emptyFeed;
    // if (image.isNotEmpty) return image;

    final random = Random();
    final id = random.nextInt(71);

    return 'https://i.pravatar.cc/150?img=$id';
  }

  String get _cacheKey {
    final uri = Uri.parse(_image);
    final path = uri.path;
    final query = uri.query;

    return path + query;
  }

  @override
  Widget build(BuildContext context) {
    return ImageLoader1(
        image,
        fit: fit,
        width: width,
        height: height,
        // dimension: dimension,
        // radius: radius,
        // rounded: rounded,
    );
    return Container(
      decoration: decoration,
      clipBehavior: clipBehavior,
      height: height,
      width: width,
      child: _image.isUrl
          // ? CachedNetworkImage(
          //     key: ValueKey(Uri.parse(_image).path),
          //     imageUrl: _image,
          //     fit: fit,
          //     // cacheKey: Uri.parse(_image).path,
          //     cacheKey: _cacheKey,
          //     cacheManager: CustomCacheManager(),
          //     placeholder: (context, url) => _ImagePlaceHolder(),
          //     errorWidget: (_, __, ___) => Icon(
          //       Icons.error,
          //       color: Colors.red.shade300,
          //     ),
          //   )
          ? ImageAzag(
              _image,
              fit: fit,
              width: width,
              height: height,
            )
// ? Image.network(
          //     _image,
          //     height: widget.height, // height,
          //     width: widget.width, // width,
          //     fit: widget.fit,
          //   )
          : _image.pathIsAsset
              ? Image.asset(
                  _image,
                  height: 100, // height,
                  width: 100, // width,
                  fit: fit,
                )
              : Image.file(
                  File(_image),
                  height: height,
                  width: width,
                  fit: fit,
                ),
    );
  }
}

class MyImageItem extends StatefulWidget {
  final String imageUrl;
  const MyImageItem({super.key, required this.imageUrl});

  @override
  State<MyImageItem> createState() => _MyImageItemState();
}

class _MyImageItemState extends State<MyImageItem>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context); // Required to make keepAlive work
    return Image.network(widget.imageUrl);
  }

  @override
  bool get wantKeepAlive => true;
}

final _svgFutureProvider = FutureProvider.family<File, String>(
    (_, url) => DefaultCacheManager().getSingleFile(url));

class CachedSvgImage extends ConsumerWidget {
  const CachedSvgImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.baseColor,
    this.iconColor,
  });

  final String url;
  final double? width;
  final double? height;
  final Color? baseColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final svgAsyncValue = ref.watch(_svgFutureProvider(url));

    return svgAsyncValue.when(
      loading: () => _ImagePlaceHolder(baseColor: baseColor),
      error: (_, __) => const Icon(Icons.error),
      data: (file) {
        return SvgPicture.file(
          file,
          width: width,
          height: height,
          colorFilter: iconColor == null
              ? null
              : ColorFilter.mode(iconColor!, BlendMode.srcIn),
        );
      },
    );
  }
}

class DataLoader extends StatelessWidget {
  const DataLoader({
    super.key,
    this.radius = 12.0,
    this.height,
    this.width,
    this.margin,
    this.baseColor,
    this.highlightColor,
    this.child,
  });

  final double radius;
  final double? height;
  final double? width;
  final EdgeInsets? margin;
  final Color? baseColor;
  final Color? highlightColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Container(
          height: height,
          width: width,
          margin: margin,
          child: Shimmer.fromColors(
            baseColor: baseColor ?? Colors.grey.shade200,
            highlightColor: highlightColor ?? Colors.grey.shade100,
            enabled: true,
            child: SizedBox(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
        if (child != null) child!
      ],
    );
  }
}

class CustomLoadingWidget extends StatelessWidget {
  const CustomLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView.separated(
            itemCount: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (_, __) => const SizedBox(height: 16.0),
            itemBuilder: (_, __) {
              return DataLoader(
                height: 100.0,
                baseColor: Colors.grey.shade100,
                highlightColor: Colors.grey.shade200,
                child: const Row(
                  children: <Widget>[
                    DataLoader(
                      width: 50.0,
                      height: 50.0,
                      radius: 25.0,
                      margin: EdgeInsets.all(16.0),
                    ),
                    Expanded(
                      child: Column(
                        children: <Widget>[
                          DataLoader(
                            width: double.infinity,
                            height: 20.0,
                            radius: 10.0,
                            margin: EdgeInsets.only(right: 40.0, top: 15.0),
                          ),
                          DataLoader(
                            width: double.infinity,
                            height: 15.0,
                            radius: 10.0,
                            margin: EdgeInsets.only(right: 140.0, top: 15.0),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const DataLoader(
          width: double.infinity,
          height: 50.0,
          margin: EdgeInsets.symmetric(vertical: 15.0),
        )
      ],
    );
  }
}
