// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer ONLY (`lib/presentation/widgets/`).
// High-performance Emerald & Gold Glassmorphism primitives adapting to
// Light, Sepia, and Dark reading themes. Designed for locked 60/120fps on
// Android by avoiding expensive live BackdropFilter passes over scrolling PDFs.
// ============================================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../logic/controllers/theme_controller.dart';

/// Harmonized Emerald & Gold Glassmorphism color tokens for Light, Sepia, and Dark themes.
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
  final Color accentSecondary;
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
    required this.accentSecondary,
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
            Color(0xFFECF7F4),
            Color(0xFFF8FAF9),
            Color(0xFFFDF6E7),
          ],
          primaryOrbColor: Color(0x3D10B981),
          secondaryOrbColor: Color(0x33D97706),
          glassFillStart: Color(0xF0FFFFFF),
          glassFillEnd: Color(0xDCF3F9F7),
          glassBorder: Color(0xE6FFFFFF),
          glassShadow: Color(0x14062C27),
          accent: Color(0xFF0F766E),
          accentSecondary: Color(0xFFD97706),
          accentForeground: Colors.white,
          textPrimary: Color(0xFF0B2522),
          textSecondary: Color(0xFF47605C),
          activeHighlightFill: Color(0x1F0F766E),
          bookmarkActive: Color(0xFFD97706),
        );

      case ReadingThemeMode.sepia:
        return const GlassThemePalette(
          backdropGradient: <Color>[
            Color(0xFFF7EFE1),
            Color(0xFFF0E4CE),
            Color(0xFFE8D7BA),
          ],
          primaryOrbColor: Color(0x3DD97706),
          secondaryOrbColor: Color(0x2E0F766E),
          glassFillStart: Color(0xF2FCF6EA),
          glassFillEnd: Color(0xE0EEDFC4),
          glassBorder: Color(0xE6FFF9EE),
          glassShadow: Color(0x1A3B2F2F),
          accent: Color(0xFF8B5E3C),
          accentSecondary: Color(0xFFB45309),
          accentForeground: Color(0xFFFFFBF2),
          textPrimary: Color(0xFF352822),
          textSecondary: Color(0xFF6B5444),
          activeHighlightFill: Color(0x248B5E3C),
          bookmarkActive: Color(0xFFB45309),
        );

      case ReadingThemeMode.dark:
        return const GlassThemePalette(
          backdropGradient: <Color>[
            Color(0xFF061014),
            Color(0xFF0B1C22),
            Color(0xFF10252C),
          ],
          primaryOrbColor: Color(0x3814B8A6),
          secondaryOrbColor: Color(0x2EF59E0B),
          glassFillStart: Color(0xE6132830),
          glassFillEnd: Color(0xD90C1C23),
          glassBorder: Color(0x2BFFFFFF),
          glassShadow: Color(0x55000000),
          accent: Color(0xFF2DD4BF),
          accentSecondary: Color(0xFFFBBF24),
          accentForeground: Color(0xFF04221F),
          textPrimary: Color(0xFFF0FDFA),
          textSecondary: Color(0xFF94B2B0),
          activeHighlightFill: Color(0x292DD4BF),
          bookmarkActive: Color(0xFFFBBF24),
        );
    }
  }
}

/// High-performance frosted glass container.
/// Uses crisp multi-stop translucent glass gradients & specular borders by default
/// (zero GPU blur stalls), with optional lightweight `BackdropFilter` for static dialogs.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final GlassThemePalette palette;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blurSigma;
  final bool enableBlur;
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
    this.blurSigma = 10.0,
    this.enableBlur = false,
    this.width,
    this.height,
    this.borderColorOverride,
    this.gradientOverride,
  });

  @override
  Widget build(BuildContext context) {
    final Widget surface = Container(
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
    );

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.glassShadow,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: enableBlur
            ? BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: blurSigma.clamp(0.0, 12.0),
                  sigmaY: blurSigma.clamp(0.0, 12.0),
                ),
                child: surface,
              )
            : surface,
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
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isActive
                  ? resolvedActiveColor.withAlpha(38)
                  : palette.textPrimary.withAlpha(10),
              border: Border.all(
                color: isActive
                    ? resolvedActiveColor.withAlpha(140)
                    : palette.glassBorder.withAlpha(110),
                width: 1.0,
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isDisabled
                  ? palette.textSecondary.withAlpha(90)
                  : (isActive ? resolvedActiveColor : palette.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cached GPU-friendly ambient gradient backdrop with soft emerald & gold light orbs.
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
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        RepaintBoundary(
          child: DecoratedBox(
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
                Positioned(
                  top: -90,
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
                Positioned(
                  bottom: -95,
                  left: -70,
                  child: IgnorePointer(
                    child: Container(
                      width: 280,
                      height: 280,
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
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Signature emerald-and-gold frosted badge crediting Parham & Amir.
class CreatorsSignatureBadge extends StatelessWidget {
  final GlassThemePalette palette;
  final bool compact;

  const CreatorsSignatureBadge({
    super.key,
    required this.palette,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: <Color>[
              Color(0xFF0A2E2A),
              Color(0xFF134E4A),
            ],
          ),
          border: Border.all(
            color: const Color(0x88F59E0B),
            width: 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.auto_awesome_rounded,
              size: 14,
              color: Color(0xFFFBBF24),
            ),
            const SizedBox(width: 6),
            const Text(
              'ساخته شده توسط',
              style: TextStyle(
                color: Color(0xCCECFDF5),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 6),
            const Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                AppConstants.creatorsLabel,
                style: TextStyle(
                  color: Color(0xFFFDE68A),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            Color(0xFF072B27),
            Color(0xFF0F3D39),
            Color(0xFF153238),
          ],
        ),
        border: Border.all(
          color: const Color(0x99F59E0B),
          width: 1.15,
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x28062C27),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color(0xFFFBBF24),
                  Color(0xFFD97706),
                ],
              ),
            ),
            child: const Icon(
              Icons.code_rounded,
              color: Color(0xFF06201D),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'طراحی و توسعه اختصاصی',
                  style: TextStyle(
                    color: Color(0xB3CCFBF1),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                const Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    AppConstants.creatorsLabel,
                    style: TextStyle(
                      color: Color(0xFFFEF3C7),
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0x24FBBF24),
              border: Border.all(
                color: const Color(0x66FBBF24),
              ),
            ),
            child: const Text(
              'v${AppConstants.appVersion}',
              style: TextStyle(
                color: Color(0xFFFDE68A),
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
