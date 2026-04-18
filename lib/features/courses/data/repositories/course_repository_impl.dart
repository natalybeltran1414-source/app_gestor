import '../../domain/entities/course.dart';
import '../../domain/entities/course_progress.dart';
import '../../domain/repositories/course_repository.dart';
import '../datasources/local_data_source.dart';

/// [CourseRepositoryImpl] materializa los contratos de dominio sirviendo como "traductor".
/// Llama y utiliza el Data Source concreto (`LocalDataSource` en este contexto) y expone sus
/// respuestas convertidas de vuelta al dominio puro de la app.
class CourseRepositoryImpl implements ICourseRepository {
  /// Base de persistencia de donde obtenemos crudos DB.
  final LocalDataSource localDataSource;

  CourseRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Course>> getCourses() async {
    return await localDataSource.getCourses(); // Delegation Simple
  }

  @override
  Future<CourseProgress> getCourseProgress(String courseId) async {
    return await localDataSource.getCourseProgress(courseId); // Delegation Simple
  }

  @override
  Future<void> updateCourseProgress(String courseId, double newProgress) async {
    return await localDataSource.updateCourseProgress(courseId, newProgress); // Delegation Simple
  }
}
