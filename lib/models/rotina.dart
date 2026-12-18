import 'exercicios.dart';

class Rotina {
  final String nome;
  final DateTime criadaEm;
  final List<Exercicio> exercicios;

  // Nome do arquivo no Storage. Só existe em rotinas lidas do bucket.
  final String? arquivo;

  Rotina({
    required this.nome,
    required this.criadaEm,
    required this.exercicios,
    this.arquivo,
  });

  // Converte a rotina em um mapa, pronto para virar JSON.
  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'criadaEm': criadaEm.toIso8601String(),
      'exercicios': exercicios.map((e) => e.toJson()).toList(),
    };
  }

  // Recria a rotina a partir do JSON lido do Storage.
  factory Rotina.fromJson(
    Map<String, dynamic> json, {
    String? arquivo,
  }) {
    final lista = json['exercicios'] as List? ?? [];

    return Rotina(
      nome: json['nome']?.toString() ?? 'Rotina sem nome',
      criadaEm: DateTime.tryParse(json['criadaEm']?.toString() ?? '') ??
          DateTime.now(),
      exercicios: lista
          .map((e) => Exercicio.fromSalvo(e as Map<String, dynamic>))
          .toList(),
      arquivo: arquivo,
    );
  }
}