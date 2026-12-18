import 'package:material_ui/material_ui.dart';

import '../models/exercicios.dart';
import '../models/rotina.dart';
import '../services/supabase_service.dart';

class MontarRotinaPage extends StatefulWidget {
  final List<Exercicio> exercicios;

  const MontarRotinaPage({
    super.key,
    required this.exercicios,
  });

  @override
  State<MontarRotinaPage> createState() => _MontarRotinaPageState();
}

class _MontarRotinaPageState extends State<MontarRotinaPage> {
  final SupabaseService supabaseService = SupabaseService();
  final TextEditingController nomeController = TextEditingController();

  // Cópia da lista, para o usuário poder remover itens daqui.
  late List<Exercicio> exercicios;

  bool salvando = false;

  @override
  void initState() {
    super.initState();
    exercicios = List.of(widget.exercicios);
  }

  @override
  void dispose() {
    nomeController.dispose();
    super.dispose();
  }

  void mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  Future<void> salvar() async {
    final nome = nomeController.text.trim();

    if (nome.isEmpty) {
      mostrarMensagem('Digite um nome para a rotina.');
      return;
    }

    if (exercicios.isEmpty) {
      mostrarMensagem('Mantenha pelo menos um exercício na rotina.');
      return;
    }

    setState(() {
      salvando = true;
    });

    try {
      final rotina = Rotina(
        nome: nome,
        criadaEm: DateTime.now(),
        exercicios: exercicios,
      );

      await supabaseService.salvarRotina(rotina);

      if (!mounted) return;

      // Fecha a tela e avisa que salvou (true).
      Navigator.pop(context, true);
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        salvando = false;
      });

      mostrarMensagem('Erro ao salvar a rotina: $erro');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Montar rotina'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome da rotina',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Exercícios selecionados (${exercicios.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Expanded(
              child: ListView.builder(
                itemCount: exercicios.length,

                itemBuilder: (context, index) {
                  final exercicio = exercicios[index];

                  return Card(
                    child: ListTile(
                      title: Text(exercicio.nome),
                      subtitle: Text(exercicio.categoria),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() {
                            exercicios.removeAt(index);
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: salvando ? null : salvar,
                icon: const Icon(Icons.cloud_upload),
                label: Text(salvando ? 'Salvando...' : 'Salvar rotina'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}