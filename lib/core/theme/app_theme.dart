import 'package:flutter/material.dart';

/// [AppTheme] define el estilo visual centralizado de la aplicación.
/// Garantiza que la UI luzca moderna, interactiva y "premium".
class AppTheme {
  /// Retorna el tema principal en modo claro.
  static ThemeData get lightTheme {
    return ThemeData(
      // Fuerza el uso de Material Design 3
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF6200EE), // Color primario dinámico
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true, // Títulos centrados por defecto
        elevation: 0,
        backgroundColor: Colors.transparent, // Aspecto limpio
        foregroundColor: Colors.black87,
      ),
      cardTheme: CardThemeData(
        elevation: 2, // Sombra sutil para las tarjetas
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16), // Bordes redondeados y modernos
        ),
      ),
    );
  }
}
