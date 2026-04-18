import '../entities/course.dart';
import '../repositories/course_repository.dart';

/// Caso de Uso [GetCoursesUseCase] responsable de obtener todos los cursos.
/// Contiene únicamente reglas de negocio, aislando la presentación de las consultas de datos.
class GetCoursesUseCase {
  /// Inyección de la interfaz del repositorio
  final ICourseRepository repository;

  GetCoursesUseCase(this.repository);

  /// Ejecuta el caso de uso y devuelve la lista de cursos a consumir por UI o Controller
  Future<List<Course>> call() async {
    return await repository.getCourses();
  }
}
