import '../entities/course_progress.dart';
import '../repositories/course_repository.dart';

/// Caso de Uso [GetProgressUseCase] para obtener el estado actual de avance de un estudiante en un curso dado.
class GetProgressUseCase {
  /// Dependencia del repositorio abstacto de cursos
  final ICourseRepository repository;

  GetProgressUseCase(this.repository);

  /// Ejecuta el caso de uso dado un [courseId] válido.
  Future<CourseProgress> call(String courseId) async {
    return await repository.getCourseProgress(courseId);
  }
}
