import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

typedef AppImagePlaceholderBuilder =
    Widget Function(BuildContext context, String url);
typedef AppImageErrorBuilder =
    Widget Function(BuildContext context, String url, Object error);

class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.path,
    this.fit,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
  });

  final String path;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final AppImagePlaceholderBuilder? placeholder;
  final AppImageErrorBuilder? errorWidget;

  bool get _isNetwork =>
      path.startsWith('http://') || path.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    if (_isNetwork) {
      return CachedNetworkImage(
        imageUrl: path,
        fit: fit,
        width: width,
        height: height,
        placeholder: placeholder,
        errorWidget: errorWidget,
      );
    }
    return Image.asset(
      path,
      fit: fit,
      width: width,
      height: height,
      frameBuilder: placeholder == null
          ? null
          : (context, child, frame, wasSyncLoaded) {
              if (frame == null && !wasSyncLoaded) {
                return placeholder!(context, path);
              }
              return child;
            },
      errorBuilder: errorWidget == null
          ? null
          : (context, error, stack) => errorWidget!(context, path, error),
    );
  }
}
