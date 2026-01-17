import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

abstract class SvgIcons {
  // ignore_for_file: constant_identifier_names
  static const home_outlined = 'assets/svgs/home_outlined.svg';
  static const home_filled = 'assets/svgs/home_filled.svg';
}

class SvgIcon extends StatelessWidget {
  const SvgIcon(this.iconPath, {super.key, this.color, this.iconSize = 24});

  final String iconPath;
  final double iconSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final NavigationBarThemeData navigationBarTheme = NavigationBarTheme.of(
      context,
    );
    final IconThemeData iconTheme = IconTheme.of(context);
    const Set<WidgetState> unselectedState = <WidgetState>{};

    return IconTheme.merge(
      data:
          navigationBarTheme.iconTheme?.resolve(unselectedState)! ??
          IconTheme.of(context),
      child: SvgPicture.asset(
        iconPath,
        height: iconSize,
        width: iconSize,
        color: color ?? iconTheme.color,
        // theme: SvgTheme(currentColor: iconTheme.color ?? Colors.yellow),
      ),
    );
  }
}
