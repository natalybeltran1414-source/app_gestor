import 'package:flutter/material.dart';
import '../../domain/entities/course.dart';
import 'custom_progress_bar.dart';

/// Unidad renderizable encapsulable [CourseCard]. Representa puramente lo netamente visual de los Cursos
/// incluyendo la conexión manual del sub-widget [CustomProgressBar].
class CourseCard extends StatelessWidget {
  /// Base visual inyectada por vista exterior.
  final Course course;
  
  /// Valor numérico a ser interpretado por su sub-barra en %.
  final double progress;
  
  /// Control de evento "touch" para redirecciones futuras.
  final VoidCallback onTap;

  const CourseCard({
    super.key,
    required this.course,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Usamos el estilar nativo del Card con un `CardTheme` sobre-escrito a borderRadius.
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap, // Acción Ripple Effect delegada arriba
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   Expanded(
                     child: Text(
                       course.title,
                       style: Theme.of(context).textTheme.titleLarge?.copyWith(
                         fontWeight: FontWeight.bold,
                       ),
                     ),
                   ),
                   // Chip de estado que se altera a base del semáforo general 'color' dictado en la App.
                   Chip(
                     label: Text(
                       course.status,
                       style: const TextStyle(color: Colors.white, fontSize: 12),
                     ),
                     backgroundColor: course.status == 'Activo' ? Colors.green : Colors.orange,
                     padding: EdgeInsets.zero,
                   ),
                 ],
               ),
               const SizedBox(height: 8),
               Text(
                 course.description,
                 style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                   color: Colors.grey.shade600,
                 ),
                 maxLines: 2, // Límite para escalamiento estético
                 overflow: TextOverflow.ellipsis, // Acortamiento dinámico extra estético
               ),
               const SizedBox(height: 16),
               
               // Renderizado dinámico condicional interno
               CustomProgressBar(progress: progress),
             ],
          ),
        ),
      ),
    );
  }
}
