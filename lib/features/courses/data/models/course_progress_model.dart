import '../../domain/entities/course_progress.dart';

/// Modelo [CourseProgressModel] que serializa los valores extraídos desde SQLite hacia entidades planas
/// extendidas de [CourseProgress].
class CourseProgressModel extends CourseProgress {
  CourseProgressModel({
    required super.courseId,
    required super.progressPercentage,
  });

  /// Transforma un resultado (query map) proveniente de SQLite en un Modelo de Dart válido.
  factory CourseProgressModel.fromJson(Map<String, dynamic> json) {
    return CourseProgressModel(
      courseId: json['courseId'],
      progressPercentage: (json['progressPercentage'] as num).toDouble(),
    );
  }

  /// Estructura el objeto a inyectar en operaciones INSERT de sqflite crudo.
  Map<String, dynamic> toJson() {
    return {
      'courseId': courseId,
      'progressPercentage': progressPercentage,
    };
  }
}
