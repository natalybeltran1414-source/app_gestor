import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_provider.dart';
import '../models/course_model.dart';
import '../models/course_progress_model.dart';

/// [LocalDataSource] agrupa las las consultas directas en lenguaje estructurado hacia SQLite.
/// Su única responsabilidad es ejecutar comandos SQL sin entender qué son a nivel de dominio.
class LocalDataSource {
  /// Dependencia configurada desde inyección (Riverpod/Provider)
  final DatabaseProvider databaseProvider;

  LocalDataSource({required this.databaseProvider});

  /// Ejecuta un SELECT `*` para todos los cursos tabulados internamente y hace Parsing hacia [CourseModel]s
  Future<List<CourseModel>> getCourses() async {
    final db = await databaseProvider.database;
    final List<Map<String, dynamic>> maps = await db.query('courses');
    return List.generate(maps.length, (i) {
      return CourseModel.fromJson(maps[i]);
    });
  }

  /// Recupera el estado de avance dado su id asíncronamente
  Future<CourseProgressModel> getCourseProgress(String courseId) async {
    final db = await databaseProvider.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'progress',
      where: 'courseId = ?',
      whereArgs: [courseId],
    );

    if (maps.isNotEmpty) {
      // Retorna valor almacenado previamente
      return CourseProgressModel.fromJson(maps.first);
    } else {
      // Respalto default en el evento de no tener avances guardados ni generados por seed
      return CourseProgressModel(courseId: courseId, progressPercentage: 0.0);
    }
  }

  /// Despacha comandos de UPDATE o REPLACE para garantizar el versionamiento de estados.
  Future<void> updateCourseProgress(String courseId, double newProgress) async {
    final db = await databaseProvider.database;
    await db.insert(
      'progress',
      {
        'courseId': courseId,
        'progressPercentage': newProgress,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
