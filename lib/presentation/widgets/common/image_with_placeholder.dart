import 'package:flutter/material.dart';

class ImageWithPlaceholder extends StatelessWidget {
  final String assetName;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ImageWithPlaceholder.asset(
    this.assetName, {
    Key? key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final placeholderSize = (width ?? height) ?? 24.0;
    return Image.asset(
      assetName,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.image,
          size: placeholderSize,
          color: Theme.of(context).disabledColor,
        );
      },
    );
  }
}
