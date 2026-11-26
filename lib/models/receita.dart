class Receita {
  final int id;
  final String? nome;
  final List<String> ingredientes;
  final List<String> instrucoes;
  final String? imagem;
  final num? tempoPreparo; // null = a API não informou
  final num? tempoCozimento; // null = a API não informou
  final int? porcoes;
  final num? avaliacao;
  final List<String> tiposRefeicao;
  final String? dificuldade;
  final String? culinaria;
  final int? caloriasPorPorcao;

  const Receita({
    required this.id,
    this.nome,
    this.ingredientes = const [],
    this.instrucoes = const [],
    this.imagem,
    this.tempoPreparo,
    this.tempoCozimento,
    this.porcoes,
    this.avaliacao,
    this.tiposRefeicao = const [],
    this.dificuldade,
    this.culinaria,
    this.caloriasPorPorcao,
  });

  /// Transforma o JSON da API em Receita.
  /// Se o JSON estiver fora do formato esperado, lança FormatException.
  factory Receita.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! int) {
      throw const FormatException('Receita sem id válido.');
    }

    return Receita(
      id: id,
      nome: _lerTexto(json['name']),
      ingredientes: _lerListaTexto(json['ingredients']),
      instrucoes: _lerListaTexto(json['instructions']),
      imagem: _lerTexto(json['image']),
      tempoPreparo: _lerNumero(json['prepTimeMinutes']),
      tempoCozimento: _lerNumero(json['cookTimeMinutes']),
      porcoes: _lerNumero(json['servings'])?.toInt(),
      avaliacao: _lerNumero(json['rating']),
      tiposRefeicao: _lerListaTexto(json['mealType']),
      dificuldade: _lerTexto(json['difficulty']),
      culinaria: _lerTexto(json['cuisine']),
      caloriasPorPorcao: _lerNumero(json['caloriesPerServing'])?.toInt(),
    );
  }

  /// Nome para mostrar na tela (nunca vazio).
  String get nomeExibicao =>
      (nome == null || nome!.trim().isEmpty) ? 'Receita sem nome' : nome!;

  /// Tempo total só existe se os dois tempos foram informados.
  num? get tempoTotal {
    if (tempoPreparo == null || tempoCozimento == null) return null;
    return tempoPreparo! + tempoCozimento!;
  }

  /// Duas receitas são iguais se tiverem o mesmo id (evita duplicata nos favoritos).
  @override
  bool operator ==(Object other) => other is Receita && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

// ---------- funções auxiliares ----------

String? _lerTexto(dynamic valor) {
  if (valor is String && valor.trim().isNotEmpty) return valor.trim();
  return null;
}

num? _lerNumero(dynamic valor) {
  if (valor is num) return valor;
  return null;
}

List<String> _lerListaTexto(dynamic valor) {
  if (valor is! List) return const [];
  return valor.whereType<String>().toList();
}