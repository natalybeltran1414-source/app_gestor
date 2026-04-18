/// Entidad principal [Course] que representa la regla de negocio de un Curso.
/// Esta clase pertenece a la capa de **Domain**, por lo que es independiente de la base de datos o UI.
class Course {
  /// Identificador único del curso
  final String id;
  
  /// Título público del curso
  final String title;
  
  /// Descripción extendida del contenido del curso
  final String description;
  
  /// Estado actual del curso (ej. 'Activo', 'Próximamente')
  final String status;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
  });
}
