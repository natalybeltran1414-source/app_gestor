import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/course_providers.dart';
import '../widgets/course_card.dart';
import 'course_detail_page.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);
/// [HomePage] Contiene la orquestación principal (La barra de navegación base inferior) y las transiciones asíncronas
/// por medio de un Scroll/PageView horizontal animado por gestos o botones.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// Controlador asignado para manejar gestualidades swipe entre vistas adyacentes horizontalmente.
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Evento accionado orgánicamente al gesticular el Swipe Izquierda o Derecha en pantalla principal.
  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  /// Evento accionado bajo comando interactivo de botones alojados en la [NavigationBar] baja
  void _onItemTapped(int index) {
    _pageController.animateToPage(
      index, // Mueve a una de las 3 Tabs implementadas
      duration: const Duration(milliseconds: 300), // Movimiento suave
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestor Educativo', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged, // Vinculación Reactiva
        children: const [
          _CoursesTab(), // Index 0
          _ProgressTab(), // Index 1
          _ProfileTab(), // Index 2
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.book), label: 'Cursos'),
          NavigationDestination(icon: Icon(Icons.insights), label: 'Progreso'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

/// [_CoursesTab] aloja la representación en Listado de la API interna.
/// Es del modo [ConsumerWidget] porque se suscribe en su Scope a lecturas directas [AsyncValue] desde Riverpod
class _CoursesTab extends ConsumerWidget {
  const _CoursesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observa universalmente a un getter maestro
    final coursesAsync = ref.watch(coursesProvider);
    // Observa el provider de búsqueda para filtrar la lista dinámicamente
    final searchQuery = ref.watch(searchQueryProvider);

    return coursesAsync.when(
      data: (allCourses) {
        // Ejecución de característica plus (Filtrado por texto insertado en tiempo real sin llamar base de datos)
        final courses = allCourses.where((course) {
          final queryLower = searchQuery.toLowerCase();
          final titleMatch = course.title.toLowerCase().contains(queryLower);
          final descMatch = course.description.toLowerCase().contains(queryLower);
          return titleMatch || descMatch;
        }).toList();

        return Column(
          children: [
            // Barra de búsqueda nativa y re-utilizable como valor estético y extra implementado
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Buscar cursos...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                ),
                onChanged: (value) {
                  // Actualiza el Riverpod Provider del filtro, redibujando el ListView automáticamente de bajada
                  ref.read(searchQueryProvider.notifier).update(value);
                },
              ),
            ),
            
            Expanded(
              child: courses.isEmpty
                  ? const Center(child: Text('No hay cursos que coincidan con la búsqueda.'))
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 20),
                      itemCount: courses.length,
                      itemBuilder: (context, index) {
                        final course = courses[index];
                        // Anidamiento del Consumer para acoplar la lectura de tarjeta por ID
                        // Esto hace que AL simular el progreso dentro del Detalle, SOLO sea re-dibujada la barra de esta capa adyacente que lo concierte.
                        return Consumer(
                          builder: (context, ref, child) {
                            // Observación aislada estricta
                            final progressAsync = ref.watch(courseProgressProvider(course.id));
                            return CourseCard(
                              course: course,
                              progress: progressAsync.value?.progressPercentage ?? 0.0,
                              onTap: () {
                                // Ruteo imperativo al pulsar con ref.invalidate refresh
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CourseDetailPage(course: course),
                                  ),
                                ).then((_) {
                                  // Cuando se usa el botón de retorno o swipe back, opcionalmente refrescamos la lista entera:
                                  ref.invalidate(coursesProvider);
                                });
                              },
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error al cargar datos: $err')),
    );
  }
}

/// Tab Dummy Demostrativo para completar los lineamientos preestablecidos
class _ProgressTab extends ConsumerWidget {
  const _ProgressTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.query_stats, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text('Resumen Global de Progreso', style: TextStyle(fontSize: 18, color: Colors.grey)),
          Text('(Próximamente)', style: TextStyle(fontSize: 14, color: Colors.grey)),
        ],
      ),
    );
  }
}

/// Tab Dummy Demostrativo para completar la navegación
class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
          SizedBox(height: 16),
          Text('Estudiante', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text('estudiante@institucion.edu', style: TextStyle(fontSize: 16, color: Colors.grey)),
        ],
      ),
    );
  }
}
