import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class DeviceInfoService {
  DeviceInfoService({DeviceInfoPlugin? plugin})
      : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;

  Future<String> getDeviceSummary() async {
    try {
      if (kIsWeb) {
        final web = await _plugin.webBrowserInfo;
        return 'Web (${web.browserName.name})';
      }
      if (Platform.isAndroid) {
        final android = await _plugin.androidInfo;
        return '${android.manufacturer} ${android.model} (Android ${android.version.release})';
      }
      if (Platform.isIOS) {
        final ios = await _plugin.iosInfo;
        return '${ios.name} ${ios.model} (iOS ${ios.systemVersion})';
      }
      return Platform.operatingSystem;
    } catch (_) {
      return 'Unknown Device';
    }
  }
}

