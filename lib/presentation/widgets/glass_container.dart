// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer ONLY (`lib/presentation/widgets/`).
// Reusable Glassmorphism design primitives adapting to Light, Sepia, and Dark
// reading themes provided by `ThemeController`.
// ============================================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import '../../logic/controllers/theme_controller.dart';

/// Harmonized Glassmorphism color tokens for Light, Sepia, and Dark themes.
@immutable
class GlassThemePalette {
  final List<Color> backdropGradient;
  final Color primaryOrbColor;
  final Color secondaryOrbColor;
  final Color glassFillStart;
  final Color glassFillEnd;
  final Color glassBorder;
  final Color glassShadow;
  final Color accent;
  final Color accentForeground;
  final Color textPrimary;
  final Color textSecondary;
  final Color activeHighlightFill;
  final Color bookmarkActive;

  const GlassThemePalette({
    required this.backdropGradient,
    required this.primaryOrbColor,
    required this.secondaryOrbColor,
    required this.glassFillStart,
    required this.glassFillEnd,
    required this.glassBorder,
    required this.glassShadow,
    required this.accent,
    required this.accentForeground,
    required this.textPrimary,
    required this.textSecondary,
    required this.activeHighlightFill,
    required this.bookmarkActive,
  });

  factory GlassThemePalette.of(ReadingThemeMode mode) {
    switch (mode) {
      case ReadingThemeMode.light:
        return const GlassThemePalette(
          backdropGradient: <Color>[
            Color(0xFFE8F0FE),
            Color(0xFFF6F8FC),
            Color(0xFFE0F2FE),
          ],
          primaryOrbColor: Color(0x5538BDF8),
          secondaryOrbColor: Color(0x446366F1),
          glassFillStart: Color(0xCCFFFFFF),
          glassFillEnd: Color(0x99F1F5F9),
          glassBorder: Color(0xCCFFFFFF),
          glassShadow: Color(0x180F172A),
          accent: Color(0xFF2563EB),
          accentForeground: Colors.white,
          textPrimary: Color(0xFF0F172A),
          textSecondary: Color(0xFF475569),
          activeHighlightFill: Color(0x222563EB),
          bookmarkActive: Color(0xFFD97706),
        );

      case ReadingThemeMode.sepia:
        return const GlassThemePalette(
          backdropGradient: <Color>[
            Color(0xFFF5EBDA),
            Color(0xFFEDE0C8),
            Color(0xFFE5D1B0),
          ],
          primaryOrbColor: Color(0x55D97706),
          secondaryOrbColor: Color(0x44A16207),
          glassFillStart: Color(0xD4FBF5E8),
          glassFillEnd: Color(0xA8EADBC1),
          glassBorder: Color(0xCCFFF8EB),
          glassShadow: Color(0x1C3B2F2F),
          accent: Color(0xFF8B5E3C),
          accentForeground: Color(0xFFFFFBF2),
          textPrimary: Color(0xFF3B2F2F),
          textSecondary: Color(0xFF6B5444),
          activeHighlightFill: Color(0x248B5E3C),
          bookmarkActive: Color(0xFFB45309),
        );

      case ReadingThemeMode.dark:
        return const GlassThemePalette(
          backdropGradient: <Color>[
            Color(0xFF060B18),
            Color(0xFF0F172A),
            Color(0xFF132238),
          ],
          primaryOrbColor: Color(0x440EA5E9),
          secondaryOrbColor: Color(0x446366F1),
          glassFillStart: Color(0xB81E293B),
          glassFillEnd: Color(0x8A0F172A),
          glassBorder: Color(0x33FFFFFF),
          glassShadow: Color(0x55000000),
          accent: Color(0xFF38BDF8),
          accentForeground: Color(0xFF06131F),
          textPrimary: Color(0xFFF1F5F9),
          textSecondary: Color(0xFF94A3B8),
          activeHighlightFill: Color(0x2B38BDF8),
          bookmarkActive: Color(0xFFFBBF24),
        );
    }
  }
}

/// Frosted glass container using `BackdropFilter` with hairline border and soft depth.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final GlassThemePalette palette;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blurSigma;
  final double? width;
  final double? height;
  final Color? borderColorOverride;
  final List<Color>? gradientOverride;

  const GlassContainer({
    super.key,
    required this.child,
    required this.palette,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.padding,
    this.margin,
    this.blurSigma = 18.0,
    this.width,
    this.height,
    this.borderColorOverride,
    this.gradientOverride,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.glassShadow,
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: gradientOverride ??
                    <Color>[
                      palette.glassFillStart,
                      palette.glassFillEnd,
                    ],
              ),
              border: Border.all(
                color: borderColorOverride ?? palette.glassBorder,
                width: 1.1,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Compact tactile frosted icon button for glass toolbars.
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final GlassThemePalette palette;
  final bool isActive;
  final Color? activeColor;
  final double size;

  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.palette,
    this.isActive = false,
    this.activeColor,
    this.size = 38,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onPressed == null;
    final Color resolvedActiveColor = activeColor ?? palette.accent;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isActive
                  ? resolvedActiveColor.withAlpha(42)
                  : Colors.transparent,
              border: Border.all(
                color: isActive
                    ? resolvedActiveColor.withAlpha(140)
                    : palette.glassBorder.withAlpha(90),
                width: 1.0,
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isDisabled
                  ? palette.textSecondary.withAlpha(95)
                  : (isActive ? resolvedActiveColor : palette.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft ambient gradient backdrop with blurred light orbs behind glass surfaces.
class GlassAmbientBackdrop extends StatelessWidget {
  final GlassThemePalette palette;
  final Widget child;

  const GlassAmbientBackdrop({
    super.key,
    required this.palette,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: palette.backdropGradient,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Top-right soft luminous orb
          Positioned(
            top: -80,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      palette.primaryOrbColor,
                      palette.primaryOrbColor.withAlpha(0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Bottom-left soft secondary orb
          Positioned(
            bottom: -90,
            left: -70,
            child: IgnorePointer(
              child: Container(
                width: 290,
                height: 290,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      palette.secondaryOrbColor,
                      palette.secondaryOrbColor.withAlpha(0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
