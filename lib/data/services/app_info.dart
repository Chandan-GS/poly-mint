import 'package:package_info_plus/package_info_plus.dart';

/// The installed app's version, written on every ledger record so the
/// dashboard can tell which build produced it.
class AppInfo {
  const AppInfo(this.version);

  /// `versionName+buildNumber`, e.g. `1.1.0+2`.
  final String version;

  static Future<AppInfo> load() async {
    try {
      final p = await PackageInfo.fromPlatform();
      return AppInfo('${p.version}+${p.buildNumber}');
    } catch (_) {
      return const AppInfo('unknown');
    }
  }
}
