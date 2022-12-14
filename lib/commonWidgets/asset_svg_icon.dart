import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class AssetSvgIcon extends StatelessWidget {
  final String iconName;
  final Color? color;
  final double? height;
  final double? width;

  const AssetSvgIcon({
    required this.iconName,
    this.color,
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/svgIcons/$iconName.svg',
      color: color,
      height: height,
      width: width,
    );
  }
}
