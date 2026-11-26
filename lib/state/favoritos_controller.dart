import 'package:flutter/foundation.dart';

import '../models/receita.dart';

/// Única fonte de verdade dos favoritos (fica só na memória, durante a sessão).
/// Usa o id da receita pra nunca duplicar.
class FavoritosController extends ChangeNotifier {
  final Map<int, Receita> _itens = {};

  /// Lista dos favoritos, na ordem em que foram adicionados.
  List<Receita> get itens => List.unmodifiable(_itens.values);

  bool get vazio => _itens.isEmpty;

  bool ehFavorito(int id) => _itens.containsKey(id);

  /// Adiciona se não estiver, remove se já estiver.
  void alternar(Receita receita) {
    if (_itens.containsKey(receita.id)) {
      _itens.remove(receita.id);
    } else {
      _itens[receita.id] = receita;
    }
    notifyListeners();
  }

  void remover(int id) {
    if (_itens.remove(id) != null) {
      notifyListeners();
    }
  }
}

/// Instância única usada pelo app inteiro.
final favoritos = FavoritosController();