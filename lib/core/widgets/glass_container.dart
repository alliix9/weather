import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur;
  final Color? opacityColor;
  final double opacity;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final List<Color>? borderGradient;
  final bool hasGlow;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 24.0,
    this.blur = 18.0,
    this.opacityColor,
    this.opacity = 0.15,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.onTap,
    this.borderGradient,
    this.hasGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderGradientColors = borderGradient ??
        [
          Colors.white.withOpacity(0.45),
          Colors.white.withOpacity(0.08),
          Colors.white.withOpacity(0.20),
        ];

    Widget content = Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: hasGlow
                ? AppColors.primaryBlue.withOpacity(0.3)
                : Colors.black.withOpacity(0.2),
            blurRadius: hasGlow ? 24 : 16,
            spreadRadius: hasGlow ? 2 : 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding ?? const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              color: opacityColor?.withOpacity(opacity) ??
                  Colors.white.withOpacity(opacity),
              border: Border.all(
                color: Colors.white.withOpacity(0.25),
                width: 1.2,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (opacityColor ?? Colors.white).withOpacity(opacity + 0.08),
                  (opacityColor ?? Colors.white).withOpacity(opacity - 0.05),
                ],
              ),
            ),
            child: Stack(
              children: [
                // Top subtle glass reflection line
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: borderGradientColors,
                      ),
                    ),
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }
}
