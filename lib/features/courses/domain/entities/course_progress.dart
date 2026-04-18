/// Entidad [CourseProgress] que representa el avance que un usuario tiene sobre un [Course].
/// Pertenece estricatmente a la capa de dominio.
class CourseProgress {
  /// Identificador del curso asociado al progreso
  final String courseId;
  
  /// Porcentaje de progreso numérico (0.0 a 100.0)
  final double progressPercentage;

  CourseProgress({
    required this.courseId,
    required this.progressPercentage,
  });
}
