import 'package:flutter/material.dart';

/// Un progreso visual altamente parametrizable según las necesidades visuales,
/// incorporando transiciones animadas con [TweenAnimationBuilder].
class CustomProgressBar extends StatelessWidget {
  /// Representa un número entre 0 y 100 absoluto.
  final double progress;
  
  /// Alterna un formato circular [CircularProgressIndicator] o un clásico [LinearProgressIndicator]
  final bool isCircular;

  const CustomProgressBar({
    super.key,
    required this.progress,
    this.isCircular = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isCircular) {
      // Implementación asíncrona de Animación con un componente circular.
      return TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: progress / 100), // La escala original nativa dictamina usar 0.0 a 1.0.
        duration: const Duration(seconds: 1), // Transicioón duradera para denotar cambio (1 segundo).
        builder: (context, value, _) => Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: CircularProgressIndicator(
                value: value, // Expone el fotograma al builder
                strokeWidth: 8,
                backgroundColor: Colors.grey.shade300,
                color: Theme.of(context).colorScheme.primary, // Adhiere estilarmente con tema primario Premium
              ),
            ),
            // Valor numérico formateado centrado interiormente
            Text(
              '${(value * 100).toInt()}%',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    // Variación Default (barra lineal horizontal estándar).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
             const Text('Progreso'),
             Text('${progress.toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: progress / 100),
           duration: const Duration(seconds: 1), 
           builder: (context, value, _) => LinearProgressIndicator(
            value: value, // Aplica un efecto rebote/suave progresivo a la barra linear horizontal en base a valor.
            minHeight: 10,
            backgroundColor: Colors.grey.shade300,
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ],
    );
  }
}
