import 'package:flutter_test/flutter_test.dart';

import 'package:fittrack/models/exercicios.dart';
import 'package:fittrack/models/rotina.dart';

void main() {
  test('Rotina vira JSON e volta com o mesmo conteúdo', () {
    final rotina = Rotina(
      nome: 'Treino A',
      criadaEm: DateTime(2026, 12, 17),
      exercicios: [
        Exercicio(
          id: 1,
          nome: 'Supino',
          descricao: 'Exercício para o peito',
          categoria: 'Peito',
          musculos: ['Peitoral maior'],
          equipamentos: ['Barra'],
          imagem: '',
        ),
      ],
    );

    final recuperada = Rotina.fromJson(rotina.toJson());

    expect(recuperada.nome, 'Treino A');
    expect(recuperada.criadaEm, DateTime(2026, 12, 17));
    expect(recuperada.exercicios.length, 1);
    expect(recuperada.exercicios.first.nome, 'Supino');
    expect(recuperada.exercicios.first.musculos, ['Peitoral maior']);
  });
}