import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The installed app version, e.g. "0.1.0". Tests override this.
final appVersionProvider = FutureProvider<String>((ref) async {
  final PackageInfo info = await PackageInfo.fromPlatform();
  return info.version;
});
