import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/course.dart';
import '../providers/course_providers.dart';
import '../widgets/custom_progress_bar.dart';

/// La página [CourseDetailPage] recibe una instancia directa y carga su vista expandida.
/// Escucha directamente proveedores del Riverpod vinculados a [course.id].
class CourseDetailPage extends ConsumerWidget {
  /// Dependencia directa referenciando lo cliqueado.
  final Course course;

  const CourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Escucha interactiva (reactiva): Cada vez que el valor base sea alterado e invalidado
    // este watch redibujará exclusivamente las porciones suscritas.
    final progressAsync = ref.watch(courseProgressProvider(course.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(course.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // El tag debe concordar con el Widget de origen para crear la transición unificada visualmente elegante.
            Hero(
               tag: 'course_title_${course.id}', // Tag único por curso
               child: Material(
                 color: Colors.transparent, // Fix para Hero Rendering issue.
                 child: Text(
                   course.title,
                   style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                     fontWeight: FontWeight.bold,
                   ),
                 ),
               ),
            ),
            const SizedBox(height: 8),
            Chip(
               label: Text(course.status, style: const TextStyle(color: Colors.white)),
               backgroundColor: course.status == 'Activo' ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 16),
            const Text(
              'Descripción',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
             const SizedBox(height: 8),
             Text(
               course.description,
               style: const TextStyle(fontSize: 16, height: 1.5),
             ),
             const SizedBox(height: 32),
             
             // Carta dedicada explícitamente y anclada asíncronamente a Riverpod
             Card(
               elevation: 4,
               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
               child: Padding(
                 padding: const EdgeInsets.all(16.0),
                 child: progressAsync.when(
                   data: (progress) => Column(
                     children: [
                       const Text(
                         'Tu Progreso', // Sección en detalle.
                         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                       ),
                       const SizedBox(height: 24),
                       CustomProgressBar(
                         progress: progress.progressPercentage,
                         isCircular: true, // Forma redonda seleccionada de uso.
                       ),
                       const SizedBox(height: 24),
                       ElevatedButton.icon(
                         onPressed: () {
                           // Controlador directo; Al presionar se ejecuta actualización, el Watch re-evalúa y Tween se dispara orgánico:
                           ref.read(progressControllerProvider).updateProgress(course.id, 10.0);
                         },
                         icon: const Icon(Icons.add),
                         label: const Text('Simular Avance (+10%)'),
                         style: ElevatedButton.styleFrom(
                           minimumSize: const Size(double.infinity, 50),
                           shape: RoundedRectangleBorder(
                             borderRadius: BorderRadius.circular(8),
                           ),
                         ),
                       ),
                     ],
                   ),
                   loading: () => const Center(child: CircularProgressIndicator()),
                   error: (err, stack) => Text('Error: $err'),
                 ),
               ),
             ),
          ],
        ),
      ),
    );
  }
}
