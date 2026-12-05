/// How the Sozoro logo is drawn inside the app (list headers).
///
/// The background always follows the current theme, so only the style is
/// chosen. The home screen icon is a separate setting (`AppIconVariant`).
enum LogoStyle {
  /// Neon glow on the dark theme, theme colors on the light theme.
  standard,

  /// Flat two-color rings on both themes.
  themeColor,

  /// Single color rings in the text color.
  mono;

  String get id => switch (this) {
    LogoStyle.standard => 'standard',
    LogoStyle.themeColor => 'theme_color',
    LogoStyle.mono => 'mono',
  };
}

LogoStyle logoStyleFromId(String? id) {
  return LogoStyle.values.firstWhere(
    (style) => style.id == id,
    orElse: () => LogoStyle.standard,
  );
}
