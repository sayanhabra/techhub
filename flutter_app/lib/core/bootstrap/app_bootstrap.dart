import 'package:shared_preferences/shared_preferences.dart';

/// Asynchronous loader signature for initializing local key-value preferences.
typedef SharedPreferencesLoader = Future<SharedPreferences> Function();
