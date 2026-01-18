import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

abstract class SvgIcons {
  // ignore_for_file: constant_identifier_names
  static const home_outlined = 'assets/svgs/home_outlined.svg';
  static const home_filled = 'assets/svgs/home_filled.svg';
  static const edit_outlined = 'assets/svgs/edit_outlined.svg';
}

class SvgIcon extends StatelessWidget {
  /// Constructor for loading SVG from Assets
  const SvgIcon(this.path, {super.key, this.color, this.size}) : _isRaw = false;

  /// Named constructor for loading raw SVG Strings
  const SvgIcon.raw(this.path, {super.key, this.color, this.size})
    : _isRaw = true;

  final String path;
  final double? size;
  final Color? color;
  final bool _isRaw;

  @override
  Widget build(BuildContext context) {
    // 1. Retrieve the current IconTheme.
    // This handles NavigationBar, TabBar, and standard contexts automatically.
    final IconThemeData iconTheme = IconTheme.of(context);

    // 2. Determine final size and color
    // Use the passed size, otherwise fall back to theme, otherwise default to 24.
    final double iconSize = size ?? iconTheme.size ?? 24.0;

    // Use passed color, otherwise fall back to theme color.
    final Color? iconColor = color ?? iconTheme.color;

    // 3. Create the ColorFilter (Required for flutter_svg 2.0+)
    // 'srcIn' mimics the standard Icon coloring behavior (tinting).
    final ColorFilter? colorFilter = iconColor != null
        ? ColorFilter.mode(iconColor, BlendMode.srcIn)
        : null;

    if (_isRaw) {
      return SvgPicture.string(
        path,
        width: iconSize,
        height: iconSize,
        colorFilter: colorFilter,
        fit: BoxFit.contain, // Ensures the icon scales correctly within the box
      );
    }

    return SvgPicture.asset(
      path,
      width: iconSize,
      height: iconSize,
      colorFilter: colorFilter,
      fit: BoxFit.contain,
    );
  }
}
