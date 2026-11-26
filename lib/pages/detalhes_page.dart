import 'package:flutter/material.dart';

import '../atoms/app_button.dart';
import '../models/receita.dart';
import '../state/favoritos_controller.dart';
import '../templates/base_template.dart';

class DetalhesPage extends StatelessWidget {
  const DetalhesPage({super.key});

  /// 20.0 vira "20" e 4.6 vira "4.6".
  String _formatar(num valor) {
    return valor == valor.toInt()
        ? valor.toInt().toString()
        : valor.toStringAsFixed(1);
  }

  String _minutos(num? valor) {
    return valor == null ? 'Não informado' : '${_formatar(valor)} min';
  }

  Widget _imagem(String? url) {
    final alternativa = Container(
      height: 220,
      width: double.infinity,
      color: Colors.deepOrange.shade50,
      child: const Center(
        child: Icon(Icons.restaurant, size: 64, color: Colors.deepOrange),
      ),
    );

    if (url == null) return alternativa;

    return Image.network(
      url,
      height: 220,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progresso) {
        if (progresso == null) return child;
        return Container(
          height: 220,
          width: double.infinity,
          color: Colors.deepOrange.shade50,
          child: const Center(child: CircularProgressIndicator()),
        );
      },
      errorBuilder: (_, __, ___) => alternativa,
    );
  }

  Widget _titulo(String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final argumento = ModalRoute.of(context)?.settings.arguments;

    // proteção: se chegar algo que não é uma receita, mostra aviso
    if (argumento is! Receita) {
      return BaseTemplate(
        titulo: 'Detalhes',
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Não foi possível abrir esta receita.'),
              const SizedBox(height: 16),
              AppButton(
                texto: 'Voltar',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      );
    }

    final receita = argumento;

    // informações extras, só entram as que a API realmente trouxe
    final infos = <String>[
      'Preparo: ${_minutos(receita.tempoPreparo)}',
      'Cozimento: ${_minutos(receita.tempoCozimento)}',
      if (receita.tempoTotal != null)
        'Total: ${_minutos(receita.tempoTotal)}',
      if (receita.porcoes != null && receita.porcoes! > 0)
        'Porções: ${receita.porcoes}',
      if (receita.avaliacao != null)
        'Avaliação: ${_formatar(receita.avaliacao!)} ⭐',
      if (receita.dificuldade != null) 'Dificuldade: ${receita.dificuldade}',
      if (receita.culinaria != null) 'Culinária: ${receita.culinaria}',
      if (receita.caloriasPorPorcao != null)
        'Calorias/porção: ${receita.caloriasPorPorcao}',
    ];

    return BaseTemplate(
      titulo: 'Detalhes',
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: _imagem(receita.imagem),
            ),
            const SizedBox(height: 16),
            Text(
              receita.nomeExibicao,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tipo in receita.tiposRefeicao)
                  Chip(
                    label: Text(tipo),
                    backgroundColor: Colors.deepOrange.shade100,
                  ),
                for (final info in infos) Chip(label: Text(info)),
              ],
            ),
            const SizedBox(height: 16),
            ListenableBuilder(
              listenable: favoritos,
              builder: (context, _) {
                final favorito = favoritos.ehFavorito(receita.id);
                return ElevatedButton.icon(
                  onPressed: () => favoritos.alternar(receita),
                  icon: Icon(
                    favorito ? Icons.favorite : Icons.favorite_border,
                  ),
                  label: Text(
                    favorito
                        ? 'Remover dos favoritos'
                        : 'Adicionar aos favoritos',
                  ),
                );
              },
            ),
            _titulo('Ingredientes'),
            if (receita.ingredientes.isEmpty)
              const Text('Ingredientes não informados.')
            else
              for (final ingrediente in receita.ingredientes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontSize: 16)),
                      Expanded(
                        child: Text(
                          ingrediente,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
            _titulo('Modo de preparo'),
            if (receita.instrucoes.isEmpty)
              const Text('Instruções não informadas.')
            else
              for (var i = 0; i < receita.instrucoes.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.deepOrange,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          receita.instrucoes[i],
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 16),
            Center(
              child: AppButton(
                texto: 'Voltar',
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}