import 'dart:convert';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/rotina.dart';

class SupabaseService {
  // Nome do bucket criado no painel do Supabase.
  static const String _bucket = 'rotinas';

  // Salva a rotina como um arquivo JSON no Storage.
  Future<void> salvarRotina(Rotina rotina) async {
    final arquivos = Supabase.instance.client.storage.from(_bucket);

    // Rotina -> mapa -> texto JSON -> bytes (formato que o upload aceita).
    final texto = jsonEncode(rotina.toJson());
    final bytes = Uint8List.fromList(utf8.encode(texto));

    // O nome do arquivo usa a data de criação, para ser único e sem acentos.
    final nomeArquivo = '${rotina.criadaEm.millisecondsSinceEpoch}.json';

    await arquivos.uploadBinary(
      nomeArquivo,
      bytes,
      fileOptions: const FileOptions(
        contentType: 'application/json',
        upsert: true,
      ),
    );
  }

  // Lista os arquivos do bucket e converte cada um em uma Rotina.
  Future<List<Rotina>> listarRotinas() async {
    final arquivos = Supabase.instance.client.storage.from(_bucket);

    final itens = await arquivos.list();
    final rotinas = <Rotina>[];

    for (final item in itens) {
      // Ignora qualquer arquivo que não seja .json.
      if (!item.name.endsWith('.json')) continue;

      final bytes = await arquivos.download(item.name);
      final dados = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;

      // Guarda o nome do arquivo na rotina, para poder apagar depois.
      rotinas.add(Rotina.fromJson(dados, arquivo: item.name));
    }

    // Mais recentes primeiro.
    rotinas.sort((a, b) => b.criadaEm.compareTo(a.criadaEm));

    return rotinas;
  }

  // Apaga o arquivo da rotina no Storage.
  Future<void> apagarRotina(String nomeArquivo) async {
    final arquivos = Supabase.instance.client.storage.from(_bucket);

    await arquivos.remove([nomeArquivo]);
  }
}