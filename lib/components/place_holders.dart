import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shimmer/shimmer.dart';

import '../core/extensions/string.dart';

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

  String get _image => image.isEmpty
      ? 'https://dummyimage.com/400/f5f5f5/424242&text=Dummy+Image'
      : image;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: decoration,
      clipBehavior: clipBehavior,
      height: height,
      width: width,
      child: _image.isUrl
          ? CachedNetworkImage(
              imageUrl: _image,
              fit: fit,
              placeholder: (context, url) => _ImagePlaceHolder(),
              errorWidget: (_, __, ___) => Icon(
                Icons.error,
                color: Colors.red.shade300,
              ),
            )
          : _image.pathIsAsset
              ? Image.asset(
                  _image,
                  height: height,
                  width: width,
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
