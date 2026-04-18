import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/courses/presentation/pages/home_page.dart';

/// Punto de entrada principal de la aplicación.
void main() {
  // Asegura que los bindings de Flutter estén inicializados antes de correr la app (necesario para sqflite y otras operaciones asíncronas de plataforma)
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    // ProviderScope es obligatorio en la raíz de cualquier aplicación que utilice Riverpod
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

/// [MyApp] es el widget raíz de la aplicación de Gestión de Cursos.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gestor de Cursos',
      theme: AppTheme.lightTheme, // Aplica el tema premium definido globalmente
      home: const HomePage(), // Redirige a la pantalla principal
    );
  }
}
