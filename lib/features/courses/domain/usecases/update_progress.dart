import '../repositories/course_repository.dart';

/// Caso de Uso [UpdateProgressUseCase] utilizado por la UI para simular el avance progresivo.
/// Contiene validaciones estrictas del dominio para asegurar la integridad lógica del sistema.
class UpdateProgressUseCase {
  /// Inyección del repositorio de contratos.
  final ICourseRepository repository;

  UpdateProgressUseCase(this.repository);

  /// Ejecuta y persiste la actualización de avance mediante el [repository] inyectado.
  Future<void> call(String courseId, double newProgress) async {
    // Validaciones de regla de negocio pura: el porcentaje nunca será incongruente
    if (newProgress < 0 || newProgress > 100) {
      throw Exception('Progress must be between 0 and 100');
    }
    // Si la validación es satisfactoria, comanda la escritura al respository concreto.
    return await repository.updateCourseProgress(courseId, newProgress);
  }
}
