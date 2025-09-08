import 'package:flutter/material.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/locator.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system; // Default: System Mode
  final StorageService _storageService = getIt<StorageService>();

  ThemeMode get themeMode => _themeMode;

  ThemeProvider() {
    _loadTheme(); // Load saved theme on startup
  }

  Future<void> _loadTheme() async {
    String? savedTheme = await _storageService.getThemeMode();
    if (savedTheme == "light") {
      _themeMode = ThemeMode.light;
    } else if (savedTheme == "dark") {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system; // Default: System Mode
    }
    notifyListeners();
  }

  Future<void> setTheme(ThemeMode mode) async {
    _themeMode = mode;
    String modeString = mode == ThemeMode.light
        ? "light"
        : mode == ThemeMode.dark
            ? "dark"
            : "system";
     _storageService.storeItem(key: "themeMode", value: modeString);
    notifyListeners();
  }
}
