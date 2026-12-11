import 'package:material_ui/material_ui.dart';

/// Supported accent theme presets in Settings while preserving the dark arena aesthetic.
enum AppAccentTheme {
  neonCyber('Neon Cyber'),
  midnightViolet('Midnight Violet'),
  crimsonNoir('Crimson Noir');

  const AppAccentTheme(this.label);
  final String label;
}

/// Immutable palette tokens for a selected [AppAccentTheme].
class AppPalette {
  const AppPalette({
    required this.background,
    required this.backgroundDeep,
    required this.surface,
    required this.surfaceElevated,
    required this.primary,
    required this.secondary,
    required this.accentPink,
    required this.imposterRed,
    required this.crewGreen,
    required this.warningAmber,
    required this.textPrimary,
    required this.textSecondary,
    required this.glassBorder,
  });

  final Color background;
  final Color backgroundDeep;
  final Color surface;
  final Color surfaceElevated;
  final Color primary;
  final Color secondary;
  final Color accentPink;
  final Color imposterRed;
  final Color crewGreen;
  final Color warningAmber;
  final Color textPrimary;
  final Color textSecondary;
  final Color glassBorder;

  LinearGradient get primaryGradient => LinearGradient(
    colors: <Color>[primary, secondary, accentPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient get buttonGradient => LinearGradient(
    colors: <Color>[primary, accentPink],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  LinearGradient get imposterGradient => LinearGradient(
    colors: <Color>[imposterRed, accentPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient get crewGradient => LinearGradient(
    colors: <Color>[secondary, crewGreen],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static AppPalette fromPreset(AppAccentTheme preset) {
    return switch (preset) {
      AppAccentTheme.neonCyber => const AppPalette(
        background: Color(0xFF111827),
        backgroundDeep: Color(0xFF0B1120),
        surface: Color(0xFF1E293B),
        surfaceElevated: Color(0xFF283548),
        primary: Color(0xFF3B82F6),
        secondary: Color(0xFF38BDF8),
        accentPink: Color(0xFF6366F1),
        imposterRed: Color(0xFFEF4444),
        crewGreen: Color(0xFF10B981),
        warningAmber: Color(0xFFF59E0B),
        textPrimary: Color(0xFFF8FAFC),
        textSecondary: Color(0xFF94A3B8),
        glassBorder: Color(0x26FFFFFF),
      ),
      AppAccentTheme.midnightViolet => const AppPalette(
        background: Color(0xFF12131A),
        backgroundDeep: Color(0xFF0B0C12),
        surface: Color(0xFF1D1F2B),
        surfaceElevated: Color(0xFF282B3A),
        primary: Color(0xFF6366F1),
        secondary: Color(0xFF60A5FA),
        accentPink: Color(0xFF8B5CF6),
        imposterRed: Color(0xFFEF4444),
        crewGreen: Color(0xFF14B8A6),
        warningAmber: Color(0xFFF59E0B),
        textPrimary: Color(0xFFF8FAFC),
        textSecondary: Color(0xFFA1A1AA),
        glassBorder: Color(0x26FFFFFF),
      ),
      AppAccentTheme.crimsonNoir => const AppPalette(
        background: Color(0xFF141417),
        backgroundDeep: Color(0xFF0C0C0E),
        surface: Color(0xFF1F2026),
        surfaceElevated: Color(0xFF2A2B33),
        primary: Color(0xFFDC2626),
        secondary: Color(0xFF60A5FA),
        accentPink: Color(0xFFE11D48),
        imposterRed: Color(0xFFEF4444),
        crewGreen: Color(0xFF10B981),
        warningAmber: Color(0xFFF59E0B),
        textPrimary: Color(0xFFF9FAFB),
        textSecondary: Color(0xFF9CA3AF),
        glassBorder: Color(0x26FFFFFF),
      ),
    };
  }
}
