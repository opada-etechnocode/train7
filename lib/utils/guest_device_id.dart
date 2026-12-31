import 'dart:io';
import 'dart:math' show Random;

import 'package:device_info_plus/device_info_plus.dart';

import 'shared_import.dart';

/// Stable device id for guest lead dedupe (cached forever on this install).
Future<String> getOrCreateDeviceId() async {
  final String cached = getStringAsync(DEVICE_ID);
  if (cached.isNotEmpty) return cached;

  String generated = '';
  try {
    final DeviceInfoPlugin plugin = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final AndroidDeviceInfo info = await plugin.androidInfo;
      generated = (info.id).trim();
    } else if (Platform.isIOS) {
      final IosDeviceInfo info = await plugin.iosInfo;
      generated = (info.identifierForVendor ?? '').trim();
    }
  } on Object catch (e) {
    log('device_id lookup: $e');
  }

  if (generated.isEmpty) {
    generated = _randomId();
  }

  await setValue(DEVICE_ID, generated);
  return generated;
}

String _randomId() {
  final Random r = Random.secure();
  final String hex = List.generate(
    16,
    (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
  return 'dev_$hex';
}
