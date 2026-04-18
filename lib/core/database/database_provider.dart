import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// [DatabaseProvider] es un singleton responsable de inicializar y gestionar
/// la conexión con la base de datos local SQLite.
class DatabaseProvider {
  // Instancia singleton para evitar múltiples conexiones concurrentes a la DB
  static final DatabaseProvider _instance = DatabaseProvider._internal();
  Database? _database;

  /// Factory constructor que devuelve siempre la misma instancia.
  factory DatabaseProvider() => _instance;

  DatabaseProvider._internal();

  /// Obtiene la referencia a la base de datos de manera asíncrona.
  /// Si no existe, la inicializa.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Inicializa la base de datos en el path correspondiente del sistema.
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'courses_app.db');
    return await openDatabase(
      path,
      version: 2, // Incrementado para forzar actualización de nuevos cursos
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Maneja las actualizaciones cuando la version (version: 2) es mayor a la almacenada
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      await db.execute('DROP TABLE IF EXISTS progress');
      await db.execute('DROP TABLE IF EXISTS courses');
      await _onCreate(db, newVersion);
    }
  }

  /// Crea la estructura de las tablas en la primera instalación y siembra datos iniciales.
  Future<void> _onCreate(Database db, int version) async {
    // Tabla para almacenar los cursos disponibles
    await db.execute('''
      CREATE TABLE courses (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    // Tabla para almacenar el progreso de cada estudiante referenciado por ID de curso
    await db.execute('''
      CREATE TABLE progress (
        courseId TEXT PRIMARY KEY,
        progressPercentage REAL NOT NULL,
        FOREIGN KEY (courseId) REFERENCES courses (id) ON DELETE CASCADE
      )
    ''');

    // Inserta los datos dummy solicitados
    await _seedDatabase(db);
  }

  /// Puebla la base de datos con información por defecto para pruebas y evaluación.
  Future<void> _seedDatabase(Database db) async {
    final courses = [
      {'id': '1', 'title': 'Flutter Básico', 'description': 'Aprende los fundamentos de desarrollo móvil multiplataforma con Flutter. Creación de layouts, widgets básicos y estado.', 'status': 'Activo'},
      {'id': '2', 'title': 'Clean Architecture', 'description': 'Aplica Clean Architecture en Dart. Separa presentación, reglas de negocio y lógica de datos de forma escalable.', 'status': 'Activo'},
      {'id': '3', 'title': 'Riverpod State Management', 'description': 'Domina el manejo de estado reactivo moderno. Inyección de dependencias seguras en compile-time y providers avanzados.', 'status': 'Próximamente'},
      {'id': '4', 'title': 'Dart Avanzado', 'description': 'Profundiza en Dart: Programación asincrónica, streams, isolates y null safety exhaustivo.', 'status': 'Activo'},
      {'id': '5', 'title': 'Firebase con Flutter', 'description': 'Integración de servicios backend: Autenticación, Firestore, Storage y Cloud Functions en Flutter.', 'status': 'Próximamente'},
      {'id': '6', 'title': 'UI/UX para Móviles', 'description': 'Diseño de interfaces premium, animaciones avanzadas, y accesibilidad con CustomPainters.', 'status': 'Activo'},
      {'id': '7', 'title': 'Implementación de Testing', 'description': 'Desarrollo robusto mediante el uso de pruebas unitarias y de widgets integrales en Flutter.', 'status': 'Próximamente'},
    ];

    // Inserta los cursos
    for (var course in courses) {
      await db.insert('courses', course);
    }

    // Inserta el progreso base simulado
    final progresses = [
      {'courseId': '1', 'progressPercentage': 15.0},
      {'courseId': '2', 'progressPercentage': 40.0},
      {'courseId': '3', 'progressPercentage': 0.0},
      {'courseId': '4', 'progressPercentage': 85.0},
      {'courseId': '5', 'progressPercentage': 0.0},
      {'courseId': '6', 'progressPercentage': 20.0},
      {'courseId': '7', 'progressPercentage': 10.0},
    ];

    for (var progress in progresses) {
      await db.insert('progress', progress);
    }
  }
}
