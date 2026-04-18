import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_provider.dart';
import '../../data/datasources/local_data_source.dart';
import '../../data/repositories/course_repository_impl.dart';
import '../../domain/entities/course.dart';
import '../../domain/entities/course_progress.dart';
import '../../domain/repositories/course_repository.dart';
import '../../domain/usecases/get_courses.dart';
import '../../domain/usecases/get_progress.dart';
import '../../domain/usecases/update_progress.dart';

// --- SECCIÓN 1: CORE PROVIDERS ---
/// Expone el singleton de Base de Datos para el scope del sistema de estado.
final databaseProvider = Provider<DatabaseProvider>((ref) => DatabaseProvider());

/// Resuelve e inyecta la base de datos dentro del Data Source pertinente.
final localDataSourceProvider = Provider<LocalDataSource>((ref) {
  final dbProvider = ref.read(databaseProvider);
  return LocalDataSource(databaseProvider: dbProvider);
});

// --- SECCIÓN 2: REPOSITORIES ---
/// Instancia inyectable y estricta del contrato usando el Data Source local.
final courseRepositoryProvider = Provider<ICourseRepository>((ref) {
  final dataSource = ref.read(localDataSourceProvider);
  return CourseRepositoryImpl(localDataSource: dataSource);
});

// --- SECCIÓN 3: USE CASES PROVIDERS ---
/// Expone una función pura para la obtención universal de cursos.
final getCoursesUseCaseProvider = Provider<GetCoursesUseCase>((ref) {
  final repository = ref.read(courseRepositoryProvider);
  return GetCoursesUseCase(repository);
});

/// Caso de Uso estricto orientado a un id dinámico para ver su estado actual de avance.
final getProgressUseCaseProvider = Provider<GetProgressUseCase>((ref) {
  final repository = ref.read(courseRepositoryProvider);
  return GetProgressUseCase(repository);
});

/// Caso de Uso para mutación del estado.
final updateProgressUseCaseProvider = Provider<UpdateProgressUseCase>((ref) {
  final repository = ref.read(courseRepositoryProvider);
  return UpdateProgressUseCase(repository);
});

// --- SECCIÓN 4: ESTADO DE LA INTERFAZ / NOTIFIERS ---
/// FutureProvider fundamental para cargar de base de datos la lista de cursos al inicio.
final coursesProvider = FutureProvider<List<Course>>((ref) async {
  final getCourses = ref.read(getCoursesUseCaseProvider);
  return getCourses();
});

/// Proveedor parametrizado [FutureProvider.family].
/// Esto permite a la interfaz "escuchar" el estado independientemente del progreso de
/// su ID correspondiente pasándolo como variable, en un ecosistema encapsulado para cada tarjeta.
final courseProgressProvider = FutureProvider.family<CourseProgress, String>((ref, courseId) async {
  final getProgress = ref.read(getProgressUseCaseProvider);
  return getProgress(courseId);
});

/// Controlador encargado de proveer acceso rápido a las funciones asíncronas de guardado.
final progressControllerProvider = Provider((ref) => ProgressController(ref));

/// Responsabilidad de Coordinación UI <-> Domain Mutation.
class ProgressController {
  final Ref ref;
  ProgressController(this.ref);

  /// Evalúa el estado anterior asíncrono, impone límites puramente lógicos, los graba en memoria persistente, 
  /// y finalmente invalida para gatillar una nueva recarga de UI en tiempo real.
  Future<void> updateProgress(String courseId, double additionalProgress) async {
    final getProgress = ref.read(getProgressUseCaseProvider);
    final updateProgressUseCase = ref.read(updateProgressUseCaseProvider);

    // Consulta estado nativo
    final currentProgress = await getProgress(courseId);
    
    // Cálculo relacional
    double newProgress = currentProgress.progressPercentage + additionalProgress;
    
    // Fallbacks para no superar / minar límites
    if (newProgress > 100) newProgress = 100;
    if (newProgress < 0) newProgress = 0;

    // Persiste la nueva información en la base de datos a través de UseCase
    await updateProgressUseCase(courseId, newProgress);
    
    // 🔥 Invalida especificamente el progreso con [courseId] causando actualización animada local y externa:
    ref.invalidate(courseProgressProvider(courseId));
  }
}
