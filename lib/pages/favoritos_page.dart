import 'package:flutter/material.dart';

import '../organisms/prato_grid.dart';
import '../state/favoritos_controller.dart';
import '../templates/base_template.dart';

class FavoritosPage extends StatelessWidget {
  const FavoritosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseTemplate(
      titulo: 'Favoritos',
      // reconstrói quando a lista de favoritos muda
      body: ListenableBuilder(
        listenable: favoritos,
        builder: (context, _) {
          if (favoritos.vazio) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, size: 80, color: Colors.deepOrange),
                  SizedBox(height: 16),
                  Text(
                    'Você ainda não tem receitas favoritas',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Toque no coração de uma receita para guardá-la aqui.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return PratoGrid(
            receitas: favoritos.itens,
            onReceitaTap: (receita) {
              Navigator.pushNamed(context, '/detalhes', arguments: receita);
            },
          );
        },
      ),
    );
  }
}