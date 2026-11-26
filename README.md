# Saborê - Aplicativo de Receitas

Aplicativo mobile feito em Flutter que permite descobrir receitas, pesquisar por nome, ler ingredientes e instruções e escolher favoritos. Os dados vêm da API pública [DummyJSON Recipes](https://dummyjson.com/docs/recipes).

**Autor:** Felipe Sakuta

## Funcionalidades

- **Tela principal:** identidade do app, campo de pesquisa e listagem. As receitas começam a carregar na primeira abertura.
- **Listagem:** grade com nome e imagem de cada receita, com rolagem. Se a imagem faltar ou falhar, aparece um ícone de prato no lugar.
- **Pesquisa:** busca por nome no endpoint remoto, removendo espaços das pontas. Consulta vazia é recusada com aviso. O botão "Limpar" e o X do campo voltam à listagem completa.
- **Detalhes:** ingredientes, instruções numeradas na ordem original, tempos, porções, avaliação, tipo de refeição, dificuldade, culinária e calorias. A tela rola para conteúdos longos.
- **Favoritos:** adicionar e remover durante a sessão, sem duplicatas (controle pelo `id`), com uma aba própria para consultar.
- **Carregamento:** indicador de progresso e botão de pesquisa bloqueado enquanto busca.
- **Erros:** falha de rede, tempo esgotado, status diferente de 200 e JSON inesperado mostram mensagem em português e botão "Tentar novamente".
- **Ausência de resultados:** mensagens diferentes para busca sem correspondência, falha de rede e favoritos vazios.
- **Navegação:** a pesquisa e a listagem são mantidas ao trocar de aba e ao voltar dos detalhes.

## Decisões técnicas

- **Detalhe da receita:** o app reaproveita o objeto completo recebido na listagem (ele já traz ingredientes e instruções), sem chamar `/recipes/{id}`.
- **Consultas concorrentes:** cada consulta recebe um número (`_requisicao`). Quando uma resposta chega, ela só é usada se for da consulta mais recente, então uma busca antiga nunca sobrescreve uma nova. Além disso, o botão "Pesquisar" fica desabilitado durante o carregamento. A listagem inicial é carregada uma única vez, no `initState`, e não a cada reconstrução da tela.
- **Fonte única de favoritos:** a classe `FavoritosController` (um `ChangeNotifier`) guarda os favoritos na memória e é compartilhada por todas as telas.
- **Campos da API:** `rating` e os tempos são lidos como `num`; `mealType` é uma lista; tempo ausente aparece como "Não informado" (nunca como 0); o tempo total só aparece se os dois tempos existirem; porções só aparecem quando maiores que zero.

## Estrutura do projeto

```
lib/
├── atoms/        # componentes básicos (AppButton)
├── moleculas/    # PratoCard
├── organisms/    # PratoGrid
├── templates/    # BaseTemplate
├── pages/        # PrincipalPage, HomePage, DetalhesPage, FavoritosPage, PerfilPage
├── models/       # Receita
├── services/     # ReceitaService (chamadas à API)
├── state/        # FavoritosController
└── main.dart
```

## Dependências

- [`http`](https://pub.dev/packages/http) `^1.2.2` (requisições à API)
- `cupertino_icons` `^1.0.8`

## SDK utilizado

- Flutter 3.47.8 (canal stable)
- Dart SDK 3.13.7

## Como executar

1. Instale o [Flutter](https://docs.flutter.dev/get-started/install).
2. Clone o repositório e entre na pasta do projeto.
3. Baixe as dependências:
   ```
   flutter pub get
   ```
4. Rode o app em um emulador ou dispositivo conectado (é necessário ter internet):
   ```
   flutter run
   ```