import 'package:material_ui/material_ui.dart';

import '../models/exercicios.dart';
import '../services/api_service.dart';
import 'detalhes_page.dart';
import 'montar_rotina_page.dart';

class ExerciciosPage extends StatefulWidget {
  const ExerciciosPage({super.key});

  @override
  State<ExerciciosPage> createState() => _ExerciciosPageState();
}

class _ExerciciosPageState extends State<ExerciciosPage> {
  final ApiService apiService = ApiService();

  late Future<List<Exercicio>> exercicios;

  // Exercícios que o usuário marcou.
  final List<Exercicio> selecionados = [];

  @override
  void initState() {
    super.initState();
    exercicios = apiService.buscarExercicios();
  }

  bool estaSelecionado(Exercicio exercicio) {
    return selecionados.any((s) => s.id == exercicio.id);
  }

  // Marca ou desmarca um exercício.
  void alternarSelecao(Exercicio exercicio) {
    setState(() {
      if (estaSelecionado(exercicio)) {
        selecionados.removeWhere((s) => s.id == exercicio.id);
      } else {
        selecionados.add(exercicio);
      }
    });
  }

  // Abre a tela de montar rotina e espera o resultado.
  Future<void> abrirMontarRotina() async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => MontarRotinaPage(
          exercicios: List.of(selecionados),
        ),
      ),
    );

    if (!mounted) return;

    if (salvou == true) {
      setState(() {
        selecionados.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rotina salva com sucesso!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Biblioteca de exercícios'),
      ),

      // O botão só aparece quando há exercícios marcados.
      floatingActionButton: selecionados.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: abrirMontarRotina,
              icon: const Icon(Icons.playlist_add),
              label: Text('Montar rotina (${selecionados.length})'),
            ),

      body: FutureBuilder<List<Exercicio>>(
        future: exercicios,

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar exercícios:\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Nenhum exercício encontrado.'),
            );
          }

          final listaExercicios = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: listaExercicios.length,

            itemBuilder: (context, index) {
              final exercicio = listaExercicios[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),

                child: InkWell(
                  borderRadius: BorderRadius.circular(16),

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetalhesPage(
                          exercicio: exercicio,
                        ),
                      ),
                    );
                  },

                  child: Padding(
                    padding: const EdgeInsets.all(12),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                exercicio.nome,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            Checkbox(
                              value: estaSelecionado(exercicio),
                              onChanged: (_) => alternarSelecao(exercicio),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Categoria: ${exercicio.categoria}',
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Músculos: ${exercicio.musculos.join(', ')}',
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Equipamentos: ${exercicio.equipamentos.join(', ')}',
                        ),

                        const SizedBox(height: 8),

                        const Align(
                          alignment: Alignment.centerRight,
                          child: Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}