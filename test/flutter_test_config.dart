import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the app's fonts, because the stand-in test font is much wider and would change layouts.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final MapEntry(key: family, value: files) in const {
    'InterTight': ['InterTight-500', 'InterTight-600', 'InterTight-700'],
    'Phosphor': ['Phosphor'],
    'PhosphorBold': ['Phosphor-Bold'],
    'PhosphorFill': ['Phosphor-Fill'],
  }.entries) {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
  await testMain();
}
