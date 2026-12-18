
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/exercicios.dart';

class ApiService {
  static const String baseUrl = 'https://wger.de/api/v2';

  Future<int?> buscarIdiomaPortugues() async {
    final url = Uri.parse('$baseUrl/language/?limit=100');

    final resposta = await http.get(url);

    if (resposta.statusCode != 200) {
      return null;
    }

    final dados = jsonDecode(resposta.body);
    final List idiomas = dados['results'];

    for (final idioma in idiomas) {
      final nome = idioma['full_name']
          .toString()
          .toLowerCase();

      final codigo = idioma['short_name']
          .toString()
          .toLowerCase();

      if (codigo == 'pt' ||
          codigo.startsWith('pt-') ||
          nome == 'portuguese' ||
          nome == 'português') {
        return idioma['id'];
      }
    }

    return null;
  }

  Future<List<Exercicio>> buscarExercicios() async {
    final idiomaId = await buscarIdiomaPortugues();

    final url = Uri.parse(
      '$baseUrl/exerciseinfo/?limit=20',
    );

    final resposta = await http.get(url);

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(resposta.body);
      final List resultados = dados['results'];

      return resultados.map((item) {
        return Exercicio.fromJson(
          item,
          idiomaId: idiomaId,
        );
      }).toList();
    } else {
      throw Exception(
        'Erro ao carregar exercícios: ${resposta.statusCode}',
      );
    }
  }
}
