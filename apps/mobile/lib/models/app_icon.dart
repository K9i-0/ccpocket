/// Home screen icons. The first is the default; the rest are monthly
/// Supporter perks.
enum AppIconVariant {
  defaultIcon,
  lightTheme,
  darkTheme,
  lightMono,
  darkMono;

  /// Stored in the preferences.
  String get id => switch (this) {
    AppIconVariant.defaultIcon => 'default',
    AppIconVariant.lightTheme => 'light_theme',
    AppIconVariant.darkTheme => 'dark_theme',
    AppIconVariant.lightMono => 'light_mono',
    AppIconVariant.darkMono => 'dark_mono',
  };

  /// Sent to the native side. `light_outline` and `pro_copper_emerald` are
  /// the names of the icons these two replaced (the former CC icons): the
  /// iOS alternate icon and the Android activity-alias behind them keep their
  /// names, because an installed app may have one of them selected.
  String? get platformIconId => switch (this) {
    AppIconVariant.defaultIcon => null,
    AppIconVariant.lightTheme => _legacyLightOutlineId,
    AppIconVariant.darkTheme => _legacyCopperEmeraldId,
    AppIconVariant.lightMono => 'light_mono',
    AppIconVariant.darkMono => 'dark_mono',
  };

  String get previewAssetPath => switch (this) {
    AppIconVariant.defaultIcon => 'assets/icon.png',
    AppIconVariant.lightTheme => 'assets/icon_light_theme.png',
    AppIconVariant.darkTheme => 'assets/icon_dark_theme.png',
    AppIconVariant.lightMono => 'assets/icon_light_mono.png',
    AppIconVariant.darkMono => 'assets/icon_dark_mono.png',
  };
}

const _legacyLightOutlineId = 'light_outline';
const _legacyCopperEmeraldId = 'pro_copper_emerald';

/// Resolves a stored preference or the id reported by the native side.
/// The ids of the former CC icons map to the icons that replaced them.
AppIconVariant appIconVariantFromId(String? id) {
  if (id == _legacyLightOutlineId) return AppIconVariant.lightTheme;
  if (id == _legacyCopperEmeraldId) return AppIconVariant.darkTheme;
  return AppIconVariant.values.firstWhere(
    (variant) => variant.id == id,
    orElse: () => AppIconVariant.defaultIcon,
  );
}
