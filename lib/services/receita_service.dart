import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/receita.dart';

/// Erro com mensagem já pronta pra mostrar pro usuário.
class ReceitaException implements Exception {
  final String mensagem;

  const ReceitaException(this.mensagem);

  @override
  String toString() => mensagem;
}

class ReceitaService {
  static const String _host = 'dummyjson.com';
  static const Duration _tempoLimite = Duration(seconds: 15);

  /// Busca todas as receitas (limit=0 traz o conjunto completo da API).
  Future<List<Receita>> listar() {
    final uri = Uri.https(_host, '/recipes', {'limit': '0'});
    return _buscar(uri);
  }

  /// Pesquisa receitas por nome no endpoint remoto.
  /// Tira espaços das pontas e recusa consulta vazia.
  Future<List<Receita>> pesquisar(String termo) {
    final texto = termo.trim();
    if (texto.isEmpty) {
      throw const ReceitaException('Digite o nome de uma receita para pesquisar.');
    }
    final uri = Uri.https(_host, '/recipes/search', {'q': texto});
    return _buscar(uri);
  }

  Future<List<Receita>> _buscar(Uri uri) async {
    final http.Response resposta;

    // 1) faz o GET e trata falha de rede / demora demais
    try {
      resposta = await http.get(uri).timeout(_tempoLimite);
    } on TimeoutException {
      throw const ReceitaException(
        'A conexão demorou demais. Verifique sua internet e tente novamente.',
      );
    } on http.ClientException {
      throw const ReceitaException(
        'Não foi possível conectar. Verifique sua internet e tente novamente.',
      );
    }

    // 2) confere o status HTTP
    if (resposta.statusCode != 200) {
      throw ReceitaException(
        'O servidor respondeu com erro (${resposta.statusCode}). Tente novamente em instantes.',
      );
    }

    // 3) valida o corpo (JSON) antes de entregar pra interface
    try {
      final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (corpo is! Map<String, dynamic>) {
        throw const FormatException('Corpo não é um objeto JSON.');
      }

      final lista = corpo['recipes'];
      if (lista is! List) {
        throw const FormatException('Campo "recipes" ausente ou inválido.');
      }

      return lista.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Item de receita inválido.');
        }
        return Receita.fromJson(item);
      }).toList();
    } on FormatException {
      throw const ReceitaException(
        'Recebemos dados em um formato inesperado. Tente novamente.',
      );
    }
  }
}