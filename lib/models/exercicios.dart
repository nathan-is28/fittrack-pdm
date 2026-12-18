
import 'package:html/parser.dart' as html_parser;

class Exercicio {
  final int id;
  final String nome;
  final String descricao;
  final String categoria;
  final List<String> musculos;
  final List<String> equipamentos;
  final String imagem;

  Exercicio({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.categoria,
    required this.musculos,
    required this.equipamentos,
    required this.imagem,
  });

  // Remove as tags HTML da descrição.
  static String limparDescricao(String descricao) {
  final texto = html_parser.parseFragment(descricao).text;
  return texto.toString().trim();
}
  // Traduz os músculos.
  static String traduzirMusculo(String nome) {
    const traducoes = {
      'biceps brachii': 'Bíceps',
      'triceps brachii': 'Tríceps',
      'brachialis': 'Braquial',
      'brachioradialis': 'Braquiorradial',

      'pectoralis major': 'Peitoral maior',
      'pectoralis minor': 'Peitoral menor',
      'pectorals': 'Peitorais',

      'anterior deltoid': 'Deltoide anterior',
      'posterior deltoid': 'Deltoide posterior',
      'lateral deltoid': 'Deltoide lateral',
      'deltoids': 'Deltoides',

      'latissimus dorsi': 'Grande dorsal',
      'trapezius': 'Trapézio',
      'rhomboids': 'Romboides',

      'rectus abdominis': 'Reto abdominal',
      'obliquus externus': 'Oblíquo externo',
      'obliques': 'Oblíquos',
      'abs': 'Abdominais',

      'gluteus maximus': 'Glúteo máximo',
      'gluteus medius': 'Glúteo médio',
      'gluteus minimus': 'Glúteo mínimo',
      'glutes': 'Glúteos',

      'quadriceps femoris': 'Quadríceps',
      'quadriceps': 'Quadríceps',
      'biceps femoris': 'Bíceps femoral',
      'hamstrings': 'Posterior da coxa',

      'gastrocnemius': 'Gastrocnêmio',
      'soleus': 'Sóleo',
      'calves': 'Panturrilhas',

      'serratus anterior': 'Serrátil anterior',
      'erector spinae': 'Eretores da coluna',
      'lower back': 'Lombar',
      'upper back': 'Parte superior das costas',
    };

    final chave = nome.trim().toLowerCase();

    return traducoes[chave] ?? nome;
  }

  // Traduz as categorias.
  static String traduzirCategoria(String nome) {
    const traducoes = {
      'arms': 'Braços',
      'abs': 'Abdômen',
      'back': 'Costas',
      'calves': 'Panturrilhas',
      'chest': 'Peito',
      'legs': 'Pernas',
      'shoulders': 'Ombros',
      'cardio': 'Cardio',
    };

    final chave = nome.trim().toLowerCase();

    return traducoes[chave] ?? nome;
  }

  // Traduz os equipamentos.
  static String traduzirEquipamento(String nome) {
    const traducoes = {
      'barbell': 'Barra',
      'dumbbell': 'Halter',
      'gym mat': 'Colchonete',
      'swiss ball': 'Bola suíça',
      'pull-up bar': 'Barra fixa',
      'bench': 'Banco',
      'incline bench': 'Banco inclinado',
      'kettlebell': 'Peso russo (kettlebell)',
      'resistance band': 'Faixa elástica',
      'cable': 'Cabo',
      'machine': 'Máquina',
      'ez barbell': 'Barra EZ',
      'body weight': 'Peso corporal',
      'none': 'Peso corporal',
    };

    final chave = nome.trim().toLowerCase();

    return traducoes[chave] ?? nome;
  }

  // Converte os dados recebidos da API em um objeto Exercicio.
  factory Exercicio.fromJson(
    Map<String, dynamic> json, {
    int? idiomaId,
  }) {
    final traducoes = json['translations'] as List? ?? [];

    // Procura a tradução em português.
    final traducaoPortugues = traducoes.where((t) {
      return idiomaId != null && t['language'] == idiomaId;
    }).toList();

    // Utiliza português ou outra tradução disponível.
    // Se não houver português, procura inglês (id 2 na wger).
    final traducaoIngles = traducoes.where((t) {
      return t['language'] == 2;
    }).toList();

    // Ordem de preferência: português, inglês, qualquer outra.
    final traducao = traducaoPortugues.isNotEmpty
        ? traducaoPortugues.first
        : traducaoIngles.isNotEmpty
            ? traducaoIngles.first
            : traducoes.isNotEmpty
                ? traducoes.first
                : <String, dynamic>{};

    final categoriaJson = json['category'] as Map? ?? {};

    final musculosJson = json['muscles'] as List? ?? [];

    final equipamentosJson = json['equipment'] as List? ?? [];

    final imagensJson = json['images'] as List? ?? [];

    return Exercicio(
      id: json['id'] ?? 0,

      nome: traducao['name']?.toString() ??
          'Exercício sem nome',

      descricao: limparDescricao(
        traducao['description']?.toString() ?? '',
      ),

      categoria: traduzirCategoria(
        categoriaJson['name']?.toString() ?? 'Não informada',
      ),

      musculos: musculosJson.map((m) {
        final nome = m['name_en'] ?? m['name'] ?? '';

        return traduzirMusculo(nome.toString());
      }).where((m) => m.isNotEmpty).toList(),

      equipamentos: equipamentosJson.map((e) {
        final nome = e['name']?.toString() ?? '';

        return traduzirEquipamento(nome);
      }).where((e) => e.isNotEmpty).toList(),

      imagem: imagensJson.isNotEmpty
          ? imagensJson.first['image']?.toString() ?? ''
          : '',
    );
  }
    // Converte o exercício em um mapa para ser salvo como JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'descricao': descricao,
      'categoria': categoria,
      'musculos': musculos,
      'equipamentos': equipamentos,
      'imagem': imagem,
    };
  }

  // Recria o exercício a partir do JSON que foi salvo no Storage.
  factory Exercicio.fromSalvo(Map<String, dynamic> json) {
    return Exercicio(
      id: json['id'] as int? ?? 0,
      nome: json['nome']?.toString() ?? 'Exercício sem nome',
      descricao: json['descricao']?.toString() ?? '',
      categoria: json['categoria']?.toString() ?? 'Não informada',
      musculos: List<String>.from(json['musculos'] as List? ?? []),
      equipamentos: List<String>.from(json['equipamentos'] as List? ?? []),
      imagem: json['imagem']?.toString() ?? '',
    );
  }
}
