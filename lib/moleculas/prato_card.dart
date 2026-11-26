import 'package:flutter/material.dart';

import '../models/receita.dart';

class PratoCard extends StatelessWidget {
  final Receita receita;
  final bool favorito;
  final VoidCallback onTap;
  final VoidCallback onFavoritar;

  const PratoCard({
    super.key,
    required this.receita,
    required this.favorito,
    required this.onTap,
    required this.onFavoritar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _ImagemReceita(url: receita.imagem),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton.filledTonal(
                      onPressed: onFavoritar,
                      tooltip: favorito
                          ? 'Remover dos favoritos'
                          : 'Adicionar aos favoritos',
                      icon: Icon(
                        favorito ? Icons.favorite : Icons.favorite_border,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                receita.nomeExibicao,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mostra a imagem da receita. Se não tiver endereço ou der erro ao
/// carregar, mostra um ícone no lugar (alternativa visual do RF02).
class _ImagemReceita extends StatelessWidget {
  final String? url;

  const _ImagemReceita({required this.url});

  Widget _alternativa() {
    return Container(
      color: Colors.deepOrange.shade50,
      child: const Center(
        child: Icon(Icons.restaurant, size: 40, color: Colors.deepOrange),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url == null) return _alternativa();

    return Image.network(
      url!,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progresso) {
        if (progresso == null) return child;
        return Container(
          color: Colors.deepOrange.shade50,
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (_, __, ___) => _alternativa(),
    );
  }
}