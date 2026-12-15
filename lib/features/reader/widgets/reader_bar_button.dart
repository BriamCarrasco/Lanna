// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';

class ReaderBarButton extends StatelessWidget {
  const ReaderBarButton({
    super.key,
    this.icon,
    this.label,
    this.active = false,
    this.tooltip,
    this.size = 19,
    this.color = LannaColors.textMuted,
    this.activeColor = LannaColors.accent,
    required this.onTap,
  });

  final IconData? icon;
  final String? label;
  final bool active;
  final String? tooltip;
  final double size;
  final Color color;
  final Color activeColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? activeColor : this.color;
    final child = InkWell(
      onTap: onTap,
      borderRadius: LannaRadii.brMd,
      child: Padding(
        padding: const EdgeInsets.all(LannaSpacing.s2),
        child: icon != null
            ? Icon(icon, size: size, color: color)
            : Text(
                label!,
                style: LannaType.base.copyWith(
                  fontFamily: AppFonts.serif,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
      ),
    );
    return tooltip == null ? child : Tooltip(message: tooltip, child: child);
  }
}
