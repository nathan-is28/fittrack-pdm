
import 'package:material_ui/material_ui.dart';
import '../models/exercicios.dart';

class DetalhesPage extends StatelessWidget {
  final Exercicio exercicio;

  const DetalhesPage({
    super.key,
    required this.exercicio,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do exercício'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (exercicio.imagem.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  exercicio.imagem,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 180,
                      child: Center(
                        child: Icon(Icons.image_not_supported, size: 50),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 20),

            Text(
              exercicio.nome,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            Text('Categoria: ${exercicio.categoria}'),

            const SizedBox(height: 12),

            const Text(
              'Descrição',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(exercicio.descricao),

            const SizedBox(height: 20),

            const Text(
              'Músculos trabalhados',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(exercicio.musculos.join(', ')),

            const SizedBox(height: 20),

            const Text(
              'Equipamentos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(exercicio.equipamentos.join(', ')),
          ],
        ),
      ),
    );
  }
}
