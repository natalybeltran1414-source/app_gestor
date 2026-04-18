import '../../domain/entities/course.dart';

/// Modelo de datos [CourseModel] utilizado en la capa Data (SQLite o API).
/// Maneja la serialización (JSON/Maps) necesaria excluyéndola de la entidad del dominio.
class CourseModel extends Course {
  CourseModel({
    required super.id,
    required super.title,
    required super.description,
    required super.status,
  });

  /// Transforma un diccionario predeterminado de Base de datos / JSON en una instancia segura de Dart.
  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      status: json['status'],
    );
  }

  /// Construye el Payload / Diccionario requerido por la base de datos o API.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
    };
  }
}
