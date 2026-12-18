// ignore_for_file: constant_identifier_names
import 'package:package_info_plus/package_info_plus.dart';

/// Static application configuration: the name, credits and links shown in the About and developer dialogs.
final class AppConfig {
  const AppConfig._();

  static const String NAME = 'Orbit';
  static const String COPYRIGHT = 'Copyright © 2026 dev.prateekthakur. All rights reserved.';
  static const String VENDOR = 'Prateek Thakur';
  static const String TAGLINE = 'Reclaim disk space and keep your Mac tidy.';
  static const String DESCRIPTION =
      'Orbit scans your Mac, shows exactly what is taking up room, and moves cleanup candidates to the Trash so you can review before anything is gone for good.';
  static const String REPOSITORY = 'https://github.com/prateekthakur272/Orbit';
  static const String DEVELOPER_URL = 'https://github.com/prateekthakur272';
  static const String MORE_APPS_URL = 'https://prateekthakur272.github.io/github-marketplace/';
  static const String ISSUES_URL = '$REPOSITORY/issues/new';

  /// Opened when the user clicks "Download" in the update dialog.
  static const String RELEASES_URL = '$REPOSITORY/releases/latest';

  /// GitHub REST endpoint for the latest release; used as a fallback by the update checker.
  static const String RELEASES_API_URL = 'https://api.github.com/repos/prateekthakur272/Orbit/releases/latest';
}

/// What the running app reports about itself, read from the platform at startup.
final class AppMetadata {
  const AppMetadata._();

  static String version = 'dev';
  static String build = '';
  static String get buildNumber => build.isEmpty ? '1' : build;

  /// Never throws: on failure the fallbacks stay.
  static Future<void> load() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (info.version.trim().isNotEmpty) version = info.version.trim();
      build = info.buildNumber.trim();
    } catch (_) {}
  }
}
