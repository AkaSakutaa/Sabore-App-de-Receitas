import 'package:flutter/material.dart';

import '../models/receita.dart';
import '../moleculas/prato_card.dart';
import '../state/favoritos_controller.dart';

class PratoGrid extends StatelessWidget {
  final List<Receita> receitas;
  final void Function(Receita receita) onReceitaTap;

  const PratoGrid({
    super.key,
    required this.receitas,
    required this.onReceitaTap,
  });

  @override
  Widget build(BuildContext context) {
    // Reconstrói a grade quando os favoritos mudam (coração atualiza na hora).
    return ListenableBuilder(
      listenable: favoritos,
      builder: (context, _) {
        return GridView.builder(
          itemCount: receitas.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemBuilder: (_, i) {
            final receita = receitas[i];
            return PratoCard(
              receita: receita,
              favorito: favoritos.ehFavorito(receita.id),
              onTap: () => onReceitaTap(receita),
              onFavoritar: () => favoritos.alternar(receita),
            );
          },
        );
      },
    );
  }
}