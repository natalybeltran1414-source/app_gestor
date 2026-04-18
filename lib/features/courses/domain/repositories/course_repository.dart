import '../entities/course.dart';
import '../entities/course_progress.dart';

/// Interfaz abstracta [ICourseRepository] que define los contratos (operaciones posibles)
/// para interactuar con los cursos y el estado de los estudiantes (progreso).
/// Siguiendo Clean Architecture, el dominio no sabe CÓMO se almacenan los datos.
abstract class ICourseRepository {
  /// Obtiene la lista completa de cursos disponibles
  Future<List<Course>> getCourses();
  
  /// Obtiene el porcentaje de avance de un curso específico dado su [courseId]
  Future<CourseProgress> getCourseProgress(String courseId);
  
  /// Actualiza o graba un nuevo progreso en la base de datos para un [courseId] dado su [newProgress]
  Future<void> updateCourseProgress(String courseId, double newProgress);
}
