// Theme service - dark/light mode اور customization

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode {
  system,
  light,
  dark
}

class ThemeService extends ChangeNotifier {
  static final ThemeService _instance = ThemeService._internal();
  factory ThemeService() => _instance;
  ThemeService._internal();

  AppThemeMode _themeMode = AppThemeMode.system;
  Color _primaryColor = const Color(0xFF00695C); // Dark Teal
  String _fontFamily = 'Roboto';
  bool _isLoading = false;

  AppThemeMode get themeMode => _themeMode;
  Color get primaryColor => _primaryColor;
  String get fontFamily => _fontFamily;
  bool get isLoading => _isLoading;

  // Pakistan-inspired color schemes
  static const Map<String, Color> pakistaniColors = {
    'Dark Green': Color(0xFF01411C),     // Pakistan flag green
    'Forest Green': Color(0xFF228B22),
    'Dark Teal': Color(0xFF00695C),      // Current default
    'Pakistan Green': Color(0xFF00A86B),
    'Emerald': Color(0xFF50C878),
    'Islamic Green': Color(0xFF009000),
  };

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    
    await _loadFromLocal();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load theme mode
      final themeModeString = prefs.getString('theme_mode') ?? 'system';
      _themeMode = AppThemeMode.values.firstWhere(
        (mode) => mode.toString().split('.').last == themeModeString,
        orElse: () => AppThemeMode.system,
      );
      
      // Load primary color
      final colorValue = prefs.getInt('primary_color');
      if (colorValue != null) {
        _primaryColor = Color(colorValue);
      }
      
      // Load font family
      _fontFamily = prefs.getString('font_family') ?? 'Roboto';
      
    } catch (e) {
      debugPrint('Error loading theme data: $e');
    }
  }

  Future<void> _saveToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString('theme_mode', _themeMode.toString().split('.').last);
      await prefs.setInt('primary_color', _primaryColor.value);
      await prefs.setString('font_family', _fontFamily);
      
    } catch (e) {
      debugPrint('Error saving theme data: $e');
    }
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    if (_themeMode != mode) {
      _themeMode = mode;
      await _saveToLocal();
      notifyListeners();
    }
  }

  Future<void> setPrimaryColor(Color color) async {
    if (_primaryColor != color) {
      _primaryColor = color;
      await _saveToLocal();
      notifyListeners();
    }
  }

  Future<void> setFontFamily(String fontFamily) async {
    if (_fontFamily != fontFamily) {
      _fontFamily = fontFamily;
      await _saveToLocal();
      notifyListeners();
    }
  }

  ThemeData getLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryColor,
        brightness: Brightness.light,
      ),
      fontFamily: _fontFamily,
      
      // AppBar theme
      appBarTheme: AppBarTheme(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 2.0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 20.0,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      
      // Card theme
      cardTheme: const CardThemeData(
        elevation: 4.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12.0)),
        ),
      ),
      
      // Button themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          elevation: 3.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        ),
      ),
      
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
      ),
      
      // Navigation theme
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: _primaryColor.withOpacity(0.2),
        labelTextStyle: MaterialStateProperty.all(
          TextStyle(fontFamily: _fontFamily),
        ),
      ),
      
      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: _primaryColor, width: 2.0),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      ),
      
      // Text themes
      textTheme: TextTheme(
        displayLarge: TextStyle(fontFamily: _fontFamily),
        displayMedium: TextStyle(fontFamily: _fontFamily),
        displaySmall: TextStyle(fontFamily: _fontFamily),
        headlineLarge: TextStyle(fontFamily: _fontFamily),
        headlineMedium: TextStyle(fontFamily: _fontFamily),
        headlineSmall: TextStyle(fontFamily: _fontFamily),
        titleLarge: TextStyle(fontFamily: _fontFamily),
        titleMedium: TextStyle(fontFamily: _fontFamily),
        titleSmall: TextStyle(fontFamily: _fontFamily),
        bodyLarge: TextStyle(fontFamily: _fontFamily),
        bodyMedium: TextStyle(fontFamily: _fontFamily),
        bodySmall: TextStyle(fontFamily: _fontFamily),
        labelLarge: TextStyle(fontFamily: _fontFamily),
        labelMedium: TextStyle(fontFamily: _fontFamily),
        labelSmall: TextStyle(fontFamily: _fontFamily),
      ),
    );
  }

  ThemeData getDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryColor,
        brightness: Brightness.dark,
      ),
      fontFamily: _fontFamily,
      
      // AppBar theme
      appBarTheme: AppBarTheme(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 2.0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 20.0,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      
      // Card theme
      cardTheme: const CardThemeData(
        elevation: 4.0,
        color: Color(0xFF2C2C2C),
      ),
      
      // Button themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          elevation: 3.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        ),
      ),
      
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
      ),
      
      // Navigation theme
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF1E1E1E),
        indicatorColor: _primaryColor.withOpacity(0.3),
        labelTextStyle: MaterialStateProperty.all(
          TextStyle(fontFamily: _fontFamily, color: Colors.white),
        ),
      ),
      
      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: _primaryColor, width: 2.0),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        fillColor: const Color(0xFF2C2C2C),
        filled: true,
      ),
      
      // Text themes for dark mode
      textTheme: TextTheme(
        displayLarge: TextStyle(fontFamily: _fontFamily, color: Colors.white),
        displayMedium: TextStyle(fontFamily: _fontFamily, color: Colors.white),
        displaySmall: TextStyle(fontFamily: _fontFamily, color: Colors.white),
        headlineLarge: TextStyle(fontFamily: _fontFamily, color: Colors.white),
        headlineMedium: TextStyle(fontFamily: _fontFamily, color: Colors.white),
        headlineSmall: TextStyle(fontFamily: _fontFamily, color: Colors.white),
        titleLarge: TextStyle(fontFamily: _fontFamily, color: Colors.white),
        titleMedium: TextStyle(fontFamily: _fontFamily, color: Colors.white),
        titleSmall: TextStyle(fontFamily: _fontFamily, color: Colors.white),
        bodyLarge: TextStyle(fontFamily: _fontFamily, color: Colors.white70),
        bodyMedium: TextStyle(fontFamily: _fontFamily, color: Colors.white70),
        bodySmall: TextStyle(fontFamily: _fontFamily, color: Colors.white60),
        labelLarge: TextStyle(fontFamily: _fontFamily, color: Colors.white),
        labelMedium: TextStyle(fontFamily: _fontFamily, color: Colors.white),
        labelSmall: TextStyle(fontFamily: _fontFamily, color: Colors.white),
      ),
    );
  }

  ThemeMode getThemeMode() {
    switch (_themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  bool isDarkMode(BuildContext context) {
    switch (_themeMode) {
      case AppThemeMode.light:
        return false;
      case AppThemeMode.dark:
        return true;
      case AppThemeMode.system:
        return MediaQuery.of(context).platformBrightness == Brightness.dark;
    }
  }

  // Preset theme combinations
  Future<void> applyPresetTheme(String presetName) async {
    switch (presetName) {
      case 'Pakistan Classic':
        await setPrimaryColor(pakistaniColors['Dark Green']!);
        await setFontFamily('Roboto');
        break;
      case 'Modern Business':
        await setPrimaryColor(pakistaniColors['Dark Teal']!);
        await setFontFamily('Roboto');
        break;
      case 'Emerald Professional':
        await setPrimaryColor(pakistaniColors['Emerald']!);
        await setFontFamily('Roboto');
        break;
      case 'Forest Enterprise':
        await setPrimaryColor(pakistaniColors['Forest Green']!);
        await setFontFamily('Roboto');
        break;
    }
  }

  List<String> getAvailablePresets() {
    return [
      'Pakistan Classic',
      'Modern Business',
      'Emerald Professional',
      'Forest Enterprise',
    ];
  }

  Map<String, Color> getAvailableColors() {
    return pakistaniColors;
  }

  Future<void> resetToDefault() async {
    await setThemeMode(AppThemeMode.system);
    await setPrimaryColor(const Color(0xFF00695C));
    await setFontFamily('Roboto');
  }
}
