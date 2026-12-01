/// App-wide constants
class AppConstants {
  AppConstants._();

  /// Expected Bridge Server version (from packages/bridge/package.json)
  /// Used to check if the server needs updating
  static const String expectedBridgeVersion = '1.125.0';

  /// Maximum number of machines to keep in history
  /// Favorites are always kept, non-favorites are pruned by lastConnected
  static const int maxMachineHistory = 50;

  /// Default project path on remote machines (for SSH update commands)
  static const String defaultProjectPath = '~/Workspace/ccpocket';

  // ── External links ──

  /// Install landing page (redirects to App Store / Play Store on mobile)
  static const String installUrl = 'https://ccpocket.k9i.app';

  /// Primary share URL — uses install page for better mobile conversion
  static const String shareUrl = installUrl;

  /// Dedicated macOS download landing page (1-click DMG download)
  static const String macOSDownloadUrl = 'https://ccpocket.k9i.app/mac';

  /// Official quick-start documentation (English)
  static const String docsGettingStartedEnUrl =
      'https://ccpocket.k9i.app/docs/getting-started/';

  /// Official quick-start documentation (Japanese)
  static const String docsGettingStartedJaUrl =
      'https://ccpocket.k9i.app/ja/docs/getting-started/';

  /// Official troubleshooting guide (English)
  static const String docsTroubleshootingEnUrl =
      'https://ccpocket.k9i.app/docs/troubleshooting/';

  /// Official troubleshooting guide (Japanese)
  static const String docsTroubleshootingJaUrl =
      'https://ccpocket.k9i.app/ja/docs/troubleshooting/';

  /// Returns the locale-appropriate official quick-start docs URL.
  static String docsUrlForLocale(String languageCode) =>
      languageCode == 'ja' ? docsGettingStartedJaUrl : docsGettingStartedEnUrl;

  /// Returns the locale-appropriate official troubleshooting docs URL.
  static String troubleshootingUrlForLocale(String languageCode) =>
      languageCode == 'ja'
      ? docsTroubleshootingJaUrl
      : docsTroubleshootingEnUrl;

  /// GitHub repository URL
  static const String githubUrl = 'https://github.com/K9i-0/ccpocket';

  /// GitHub Releases filtered to macOS desktop builds (legacy fallback)
  static const String macOSReleasesUrl =
      'https://github.com/K9i-0/ccpocket/releases?q=macos';

  /// Homebrew Cask install command for CC Pocket for macOS
  static const String macOSHomebrewCommand = 'brew install --cask cc-pocket';

  /// Tailscale official website
  static const String tailscaleUrl = 'https://tailscale.com/';

  /// App Store URL (iOS)
  static const String appStoreUrl =
      'https://apps.apple.com/us/app/cc-pocket-code-anywhere/id6759188790';

  /// Play Store URL (Android)
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.k9i.ccpocket';

  /// Public privacy policy page
  static const String privacyPolicyUrl =
      'https://github.com/K9i-0/ccpocket/blob/main/PRIVACY_POLICY.md';

  /// Public Korean privacy policy page
  static const String privacyPolicyKoUrl =
      'https://github.com/K9i-0/ccpocket/blob/main/PRIVACY_POLICY.ko.md';

  /// Apple standard EULA for auto-renewable subscriptions
  static const String termsOfUseUrl =
      'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';
}
