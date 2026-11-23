import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'app_icons.dart';
export 'app_icons.dart';

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    this.size,
    this.color,
    this.semanticLabel,
    super.key,
  });
  final AppIconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    child: HugeIcon(icon: icon, size: size, color: color),
  );
}
