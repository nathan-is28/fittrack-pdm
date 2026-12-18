import 'package:material_ui/material_ui.dart';

import '../models/rotina.dart';
import '../services/supabase_service.dart';

class RotinasSalvasPage extends StatefulWidget {
  const RotinasSalvasPage({super.key});

  @override
  State<RotinasSalvasPage> createState() => _RotinasSalvasPageState();
}

class _RotinasSalvasPageState extends State<RotinasSalvasPage> {
  final SupabaseService supabaseService = SupabaseService();

  late Future<List<Rotina>> rotinas;

  @override
  void initState() {
    super.initState();
    rotinas = supabaseService.listarRotinas();
  }

  // Busca as rotinas de novo no Storage.
  Future<void> recarregar() async {
    final novaBusca = supabaseService.listarRotinas();

    setState(() {
      rotinas = novaBusca;
    });

    // Espera terminar para o indicador de "puxar para atualizar" fechar.
    // Se der erro, o FutureBuilder já mostra a mensagem na tela.
    try {
      await novaBusca;
    } catch (_) {}
  }

  // Transforma a data em texto, por exemplo: 17/12/2026.
  String formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');

    return '$dia/$mes/${data.year}';
  }

  void mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  // Pergunta se o usuário quer mesmo apagar e, se sim, apaga.
  Future<void> confirmarExclusao(Rotina rotina) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apagar rotina?'),
        content: Text('A rotina "${rotina.nome}" será removida do Storage.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );

    if (confirmou != true) return;

    final arquivo = rotina.arquivo;

    if (arquivo == null) return;

    try {
      await supabaseService.apagarRotina(arquivo);

      if (!mounted) return;

      mostrarMensagem('Rotina apagada.');

      await recarregar();
    } catch (erro) {
      if (!mounted) return;

      mostrarMensagem('Erro ao apagar a rotina: $erro');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas rotinas'),
        actions: [
          IconButton(
            onPressed: recarregar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: FutureBuilder<List<Rotina>>(
        future: rotinas,

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // ListView em volta das mensagens permite puxar para atualizar.
          if (snapshot.hasError) {
            return RefreshIndicator(
              onRefresh: recarregar,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    'Erro ao carregar rotinas:\n${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final lista = snapshot.data ?? [];

          if (lista.isEmpty) {
            return RefreshIndicator(
              onRefresh: recarregar,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: const [
                  Text(
                    'Nenhuma rotina salva ainda.\n'
                    'Marque exercícios na biblioteca e monte sua primeira rotina.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: recarregar,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: lista.length,

              itemBuilder: (context, index) {
                final rotina = lista[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),

                  child: ExpansionTile(
                    leading: const Icon(
                      Icons.list_alt,
                      color: Color(0xFFB7F36B),
                    ),

                    title: Text(
                      rotina.nome,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    subtitle: Text(
                      '${rotina.exercicios.length} exercícios • '
                      '${formatarData(rotina.criadaEm)}',
                    ),

                    children: [
                      ...rotina.exercicios.map((exercicio) {
                        return ListTile(
                          dense: true,
                          title: Text(exercicio.nome),
                          subtitle: Text(exercicio.categoria),
                        );
                      }),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => confirmarExclusao(rotina),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Apagar rotina'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}