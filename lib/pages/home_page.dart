import 'package:flutter/material.dart';

import '../atoms/app_button.dart';
import '../models/receita.dart';
import '../organisms/prato_grid.dart';
import '../services/receita_service.dart';
import '../templates/base_template.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final campoPesquisa = TextEditingController();
  final _service = ReceitaService();

  List<Receita> receitas = [];
  List<Receita>? _todas; // guarda a listagem completa pra voltar sem nova chamada
  bool carregando = false;
  String? erro; // erro de validação do campo (busca vazia)
  String? erroApi; // erro de rede, status ou JSON inválido
  String? termo; // termo da pesquisa ativa (null = listagem completa)
  int _requisicao = 0; // identifica a consulta mais recente

  @override
  void initState() {
    super.initState();
    // roda uma única vez, na primeira abertura da tela (não no build)
    _carregarListagem();
  }

  @override
  void dispose() {
    campoPesquisa.dispose();
    super.dispose();
  }

  /// Executa uma consulta controlando loading, erro e respostas atrasadas.
  Future<void> _executar(
      Future<List<Receita>> Function() busca, {
        bool listagem = false,
      }) async {
    final id = ++_requisicao;
    setState(() {
      carregando = true;
      erroApi = null;
    });

    try {
      final resultado = await busca();
      // se a tela fechou ou já existe uma consulta mais nova, ignora
      if (!mounted || id != _requisicao) return;
      setState(() {
        receitas = resultado;
        if (listagem) _todas = resultado;
        carregando = false;
      });
    } on ReceitaException catch (e) {
      if (!mounted || id != _requisicao) return;
      setState(() {
        erroApi = e.mensagem;
        carregando = false;
      });
    } catch (_) {
      if (!mounted || id != _requisicao) return;
      setState(() {
        erroApi = 'Algo deu errado. Tente novamente.';
        carregando = false;
      });
    }
  }

  void _carregarListagem() {
    _executar(_service.listar, listagem: true);
  }

  void pesquisar() {
    if (carregando) return; // evita cliques repetidos

    final texto = campoPesquisa.text.trim().replaceAll(RegExp(r'\s+'), ' ');

    if (texto.isEmpty) {
      setState(() {
        erro = 'Digite o nome de uma receita antes de pesquisar.';
      });
      return;
    }

    setState(() {
      erro = null;
      termo = texto;
    });
    _executar(() => _service.pesquisar(texto));
  }

  /// Limpa o campo e volta pra listagem completa.
  void limpar() {
    campoPesquisa.clear();
    _requisicao++; // descarta qualquer resposta que ainda esteja pendente

    if (_todas != null) {
      setState(() {
        erro = null;
        termo = null;
        erroApi = null;
        carregando = false;
        receitas = _todas!;
      });
    } else {
      setState(() {
        erro = null;
        termo = null;
      });
      _carregarListagem();
    }
  }

  void _tentarNovamente() {
    if (termo != null) {
      _executar(() => _service.pesquisar(termo!));
    } else {
      _carregarListagem();
    }
  }

  Widget _mensagem({
    required IconData icone,
    required String texto,
    required String textoBotao,
    required VoidCallback aoApertar,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 64, color: Colors.deepOrange),
          const SizedBox(height: 12),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          AppButton(texto: textoBotao, onPressed: aoApertar),
        ],
      ),
    );
  }

  Widget _conteudo() {
    if (carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (erroApi != null) {
      return _mensagem(
        icone: Icons.wifi_off,
        texto: erroApi!,
        textoBotao: 'Tentar novamente',
        aoApertar: _tentarNovamente,
      );
    }

    if (receitas.isEmpty) {
      if (termo != null) {
        return _mensagem(
          icone: Icons.search_off,
          texto: 'Nenhuma receita encontrada para "$termo".',
          textoBotao: 'Limpar pesquisa',
          aoApertar: limpar,
        );
      }
      return _mensagem(
        icone: Icons.restaurant_menu,
        texto: 'Nenhuma receita disponível no momento.',
        textoBotao: 'Tentar novamente',
        aoApertar: _tentarNovamente,
      );
    }

    return PratoGrid(
      receitas: receitas,
      onReceitaTap: (receita) {
        Navigator.pushNamed(context, '/detalhes', arguments: receita);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseTemplate(
      titulo: 'Saborê',
      leading: const Icon(Icons.restaurant_menu),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.deepOrange.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Bateu a fome?\nEncontre sua receita favorita 😋',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: campoPesquisa,
                  onSubmitted: (_) => pesquisar(),
                  onChanged: (_) {
                    // atualiza a tela pra mostrar/esconder o X e limpar o erro
                    setState(() {
                      erro = null;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Nome da receita',
                    hintText: 'Ex: pizza',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon:
                    (campoPesquisa.text.isNotEmpty || termo != null)
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Limpar pesquisa',
                      onPressed: limpar,
                    )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    errorText: erro,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: ElevatedButton(
                  onPressed: carregando ? null : pesquisar,
                  child: const Text('Pesquisar'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  termo != null ? 'Resultados para "$termo"' : 'Receitas',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (termo != null)
                TextButton(
                  onPressed: limpar,
                  child: const Text('Limpar'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(child: _conteudo()),
        ],
      ),
    );
  }
}