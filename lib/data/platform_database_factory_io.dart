import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

DatabaseFactory? createPlatformDatabaseFactory() {
  // Windows and Linux do not have a native sqflite plugin, so use the FFI
  // implementation. Android, iOS and macOS use the sqflite plugin factory
  // that Flutter registers at startup.
  if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux) {
    sqfliteFfiInit();
    return databaseFactoryFfi;
  }
  return null;
}
