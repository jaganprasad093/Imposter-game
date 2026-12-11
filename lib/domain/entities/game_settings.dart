import '../../core/theme/app_colors.dart';

/// Controls particle count and motion intensity across screens.
enum AnimationIntensity {
  low('Low', 0.4),
  medium('Medium', 1.0),
  high('High', 1.4);

  const AnimationIntensity(this.label, this.multiplier);
  final String label;
  final double multiplier;
}

/// Persisted user preferences for audio, haptics, animations, and accent theme.
class GameSettings {
  const GameSettings({
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.musicEnabled = false,
    this.animationIntensity = AnimationIntensity.medium,
    this.accentTheme = AppAccentTheme.neonCyber,
  });

  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool musicEnabled;
  final AnimationIntensity animationIntensity;
  final AppAccentTheme accentTheme;

  GameSettings copyWith({
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? musicEnabled,
    AnimationIntensity? animationIntensity,
    AppAccentTheme? accentTheme,
  }) {
    return GameSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      animationIntensity: animationIntensity ?? this.animationIntensity,
      accentTheme: accentTheme ?? this.accentTheme,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'soundEnabled': soundEnabled,
      'hapticsEnabled': hapticsEnabled,
      'musicEnabled': musicEnabled,
      'animationIntensity': animationIntensity.name,
      'accentTheme': accentTheme.name,
    };
  }

  factory GameSettings.fromJson(Map<String, dynamic> json) {
    final String intensityName =
        json['animationIntensity'] as String? ?? AnimationIntensity.medium.name;
    final String themeName =
        json['accentTheme'] as String? ?? AppAccentTheme.neonCyber.name;

    return GameSettings(
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      musicEnabled: json['musicEnabled'] as bool? ?? false,
      animationIntensity: AnimationIntensity.values.firstWhere(
        (AnimationIntensity e) => e.name == intensityName,
        orElse: () => AnimationIntensity.medium,
      ),
      accentTheme: AppAccentTheme.values.firstWhere(
        (AppAccentTheme e) => e.name == themeName,
        orElse: () => AppAccentTheme.neonCyber,
      ),
    );
  }
}
