// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE (AI AGENT SAFETY RULE):
// Scope: Presentation / UI Layer ONLY (`lib/presentation/widgets/`).
// Reusable Glassmorphism UI primitives (GlassPanel, GlassButton,
// GlassSegmentedControl, and GlassAmbientBackground).
// Does NOT modify `lib/core/`, `lib/data/`, or `lib/logic/`.
// ============================================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import '../../logic/controllers/theme_controller.dart';

/// Palette tokens tailored for authentic Glassmorphism across all 3 reading modes.
class GlassPalette {
  final ReadingThemeMode mode;

  const GlassPalette(this.mode);

  bool get isDark => mode == ReadingThemeMode.dark;
  bool get isSepia => mode == ReadingThemeMode.sepia;

  /// Base gradient behind the entire screen so frosted glass has rich light to refract.
  LinearGradient get canvasBackgroundGradient {
    switch (mode) {
      case ReadingThemeMode.light:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFE2ECF8),
            Color(0xFFEEF4FB),
            Color(0xFFE6F0FA),
          ],
        );
      case ReadingThemeMode.sepia:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFEDE0C8),
            Color(0xFFF5EBD6),
            Color(0xFFE6D5B8),
          ],
        );
      case ReadingThemeMode.dark:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF060B16),
            Color(0xFF0B1325),
            Color(0xFF0F172A),
          ],
        );
    }
  }

  /// Ambient glowing orb colors positioned behind glass panels.
  Color get primaryOrbColor {
    switch (mode) {
      case ReadingThemeMode.light:
        return const Color(0xFF38BDF8).withAlpha(65);
      case ReadingThemeMode.sepia:
        return const Color(0xFFD97706).withAlpha(48);
      case ReadingThemeMode.dark:
        return const Color(0xFF0EA5E9).withAlpha(55);
    }
  }

  Color get secondaryOrbColor {
    switch (mode) {
      case ReadingThemeMode.light:
        return const Color(0xFF6366F1).withAlpha(50);
      case ReadingThemeMode.sepia:
        return const Color(0xFFB45309).withAlpha(40);
      case ReadingThemeMode.dark:
        return const Color(0xFF6366F1).withAlpha(50);
    }
  }

  Color get tertiaryOrbColor {
    switch (mode) {
      case ReadingThemeMode.light:
        return const Color(0xFF14B8A6).withAlpha(50);
      case ReadingThemeMode.sepia:
        return const Color(0xFF92400E).withAlpha(35);
      case ReadingThemeMode.dark:
        return const Color(0xFF10B981).withAlpha(42);
    }
  }

  /// Diagonal translucent surface gradient for frosted glass containers.
  LinearGradient glassSurfaceGradient({bool isElevated = false, bool isActive = false}) {
    if (isActive) {
      switch (mode) {
        case ReadingThemeMode.light:
          return LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              const Color(0xFF0284C7).withAlpha(225),
              const Color(0xFF0369A1).withAlpha(205),
            ],
          );
        case ReadingThemeMode.sepia:
          return LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              const Color(0xFF78350F).withAlpha(225),
              const Color(0xFF92400E).withAlpha(205),
            ],
          );
        case ReadingThemeMode.dark:
          return LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              const Color(0xFF0284C7).withAlpha(190),
              const Color(0xFF1D4ED8).withAlpha(160),
            ],
          );
      }
    }

    switch (mode) {
      case ReadingThemeMode.light:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Colors.white.withAlpha(isElevated ? 205 : 170),
            Colors.white.withAlpha(isElevated ? 155 : 115),
          ],
        );
      case ReadingThemeMode.sepia:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            const Color(0xFFFFFBF2).withAlpha(isElevated ? 205 : 170),
            const Color(0xFFF3E5AB).withAlpha(isElevated ? 145 : 110),
          ],
        );
      case ReadingThemeMode.dark:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            const Color(0xFF1E293B).withAlpha(isElevated ? 195 : 160),
            const Color(0xFF0F172A).withAlpha(isElevated ? 155 : 120),
          ],
        );
    }
  }

  /// Specular 1.2px glass border color simulating light catching the glass edge.
  Color glassBorderColor({bool isActive = false}) {
    if (isActive) {
      return isDark
          ? const Color(0xFF7DD3FC).withAlpha(180)
          : Colors.white.withAlpha(220);
    }
    switch (mode) {
      case ReadingThemeMode.light:
        return Colors.white.withAlpha(215);
      case ReadingThemeMode.sepia:
        return const Color(0xFFFFF8E7).withAlpha(195);
      case ReadingThemeMode.dark:
        return Colors.white.withAlpha(38);
    }
  }

  Color get primaryText {
    switch (mode) {
      case ReadingThemeMode.light:
        return const Color(0xFF0F172A);
      case ReadingThemeMode.sepia:
        return const Color(0xFF3B2818);
      case ReadingThemeMode.dark:
        return const Color(0xFFF8FAFC);
    }
  }

  Color get secondaryText {
    switch (mode) {
      case ReadingThemeMode.light:
        return const Color(0xFF475569);
      case ReadingThemeMode.sepia:
        return const Color(0xFF6B4F35);
      case ReadingThemeMode.dark:
        return const Color(0xFF94A3B8);
    }
  }

  Color get accentColor {
    switch (mode) {
      case ReadingThemeMode.light:
        return const Color(0xFF0284C7);
      case ReadingThemeMode.sepia:
        return const Color(0xFF92400E);
      case ReadingThemeMode.dark:
        return const Color(0xFF38BDF8);
    }
  }
}

/// Core Glassmorphism container widget implementing:
/// Outer Shadow -> ClipRRect -> BackdropFilter (ImageFilter.blur) -> Gradient + Specular Border.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final GlassPalette palette;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool isElevated;
  final bool isActive;
  final VoidCallback? onTap;

  const GlassPanel({
    super.key,
    required this.child,
    required this.palette,
    this.borderRadius = 18.0,
    this.blurSigma = 16.0,
    this.padding,
    this.margin,
    this.isElevated = false,
    this.isActive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius);

    Widget panelContent = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: palette.glassSurfaceGradient(
          isElevated: isElevated,
          isActive: isActive,
        ),
        borderRadius: radius,
        border: Border.all(
          color: palette.glassBorderColor(isActive: isActive),
          width: 1.2,
        ),
      ),
      child: child,
    );

    if (onTap != null) {
      panelContent = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: panelContent,
        ),
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.isDark
                ? Colors.black.withAlpha(isElevated ? 95 : 55)
                : const Color(0xFF0F172A).withAlpha(isElevated ? 22 : 12),
            blurRadius: isElevated ? 28 : 18,
            offset: Offset(0, isElevated ? 10 : 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: panelContent,
        ),
      ),
    );
  }
}

/// Ambient multi-orb background that gives frosted glass panels rich light & color to refract.
class GlassAmbientBackground extends StatelessWidget {
  final GlassPalette palette;
  final Widget child;

  const GlassAmbientBackground({
    super.key,
    required this.palette,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: palette.canvasBackgroundGradient,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Top-right ambient light sphere
          Positioned(
            top: -90,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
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
          // Bottom-left ambient light sphere
          Positioned(
            bottom: -110,
            left: -70,
            child: IgnorePointer(
              child: Container(
                width: 360,
                height: 360,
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
          // Center-left subtle accent sphere
          Positioned(
            top: 220,
            left: 120,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      palette.tertiaryOrbColor,
                      palette.tertiaryOrbColor.withAlpha(0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Foreground interactive workspace
          child,
        ],
      ),
    );
  }
}

/// Tactile glassmorphic icon/action button used inside frosted toolbars and docks.
class GlassActionButton extends StatelessWidget {
  final IconData icon;
  final String? label;
  final String tooltip;
  final GlassPalette palette;
  final bool isActive;
  final Color? activeIconColor;
  final VoidCallback onPressed;

  const GlassActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.palette,
    required this.onPressed,
    this.label,
    this.isActive = false,
    this.activeIconColor,
  });

  @override
  Widget build(BuildContext context) {
    final Color foreground = isActive
        ? Colors.white
        : (activeIconColor ?? palette.primaryText);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(
              horizontal: label != null ? 12 : 9,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              gradient: isActive
                  ? palette.glassSurfaceGradient(isActive: true)
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        palette.isDark
                            ? Colors.white.withAlpha(20)
                            : Colors.white.withAlpha(140),
                        palette.isDark
                            ? Colors.white.withAlpha(10)
                            : Colors.white.withAlpha(85),
                      ],
                    ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: palette.glassBorderColor(isActive: isActive),
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 17, color: foreground),
                if (label != null) ...<Widget>[
                  const SizedBox(width: 6),
                  Text(
                    label!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: foreground,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
