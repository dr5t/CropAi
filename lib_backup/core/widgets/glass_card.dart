import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Frosted glassmorphism card with iOS-style blur
class GlassCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final Color color;
  final Color borderColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double borderWidth;
  final List<BoxShadow>? shadows;
  final Gradient? gradient;
  final double? width;
  final double? height;

  const GlassCard({
    super.key,
    required this.child,
    this.blur = 15,
    this.color = AppColors.glassWhite,
    this.borderColor = AppColors.glassBorder,
    this.borderRadius,
    this.padding,
    this.margin,
    this.onTap,
    this.borderWidth = 1.0,
    this.shadows,
    this.gradient,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final br = borderRadius ?? AppRadius.cardBR;
    return Container(
      width: width,
      height: height,
      margin: margin,
      child: ClipRRect(
        borderRadius: br,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              gradient: gradient,
              color: gradient == null ? color : null,
              borderRadius: br,
              border: Border.all(color: borderColor, width: borderWidth),
              boxShadow: shadows ??
                  [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.04),
                      blurRadius: 40,
                    ),
                  ],
            ),
            child: Material(
              color: Colors.transparent,
              child: onTap != null
                  ? InkWell(
                      borderRadius: br,
                      onTap: onTap,
                      splashColor: AppColors.primary.withOpacity(0.15),
                      highlightColor: AppColors.primary.withOpacity(0.05),
                      child: Padding(
                        padding: padding ?? const EdgeInsets.all(AppSpacing.md),
                        child: child,
                      ),
                    )
                  : Padding(
                      padding: padding ?? const EdgeInsets.all(AppSpacing.md),
                      child: child,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hoverable glass card — for desktop/web
class HoverGlassCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;

  const HoverGlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.borderRadius,
  });

  @override
  State<HoverGlassCard> createState() => _HoverGlassCardState();
}

class _HoverGlassCardState extends State<HoverGlassCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transform: Matrix4.identity()
          ..translate(0.0, _isHovered ? -4.0 : 0.0, 0.0),
        child: GlassCard(
          onTap: widget.onTap,
          padding: widget.padding,
          margin: widget.margin,
          borderRadius: widget.borderRadius,
          borderColor:
              _isHovered ? AppColors.primary : AppColors.glassBorder,
          borderWidth: _isHovered ? 1.5 : 1.0,
          shadows: _isHovered
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.25),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ]
              : null,
          child: widget.child,
        ),
      ),
    );
  }
}
