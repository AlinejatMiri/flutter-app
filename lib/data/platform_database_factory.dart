import 'package:sqflite_common/sqlite_api.dart';

import 'platform_database_factory_io.dart'
    if (dart.library.js_interop) 'platform_database_factory_web.dart';

/// Returns the database factory to use on the current platform, or `null`
/// when the platform's sqflite plugin already provides one (Android, iOS,
/// macOS).
DatabaseFactory? platformDatabaseFactory() => createPlatformDatabaseFactory();
