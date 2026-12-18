import 'dart:convert';

typedef VinculoArquivo = ({int produto, int posicao});
typedef CorredorArquivo = ({
  String nome,
  int posicao,
  List<VinculoArquivo> vinculos,
});

/// A referência a um produto é seu índice no vetor do próprio documento.
class ModeloArquivo {
  const ModeloArquivo(this.loja, this.produtos, this.corredores);
  final String loja;
  final List<String> produtos;
  final List<CorredorArquivo> corredores;

  String codificar() => jsonEncode({
    'formato': 'shopbud.modelo',
    'versao': 1,
    'loja': loja,
    'produtos': produtos,
    'corredores': [
      for (final c in corredores)
        {
          'nome': c.nome,
          'posicao': c.posicao,
          'vinculos': [
            for (final v in c.vinculos)
              {'produto': v.produto, 'posicao': v.posicao},
          ],
        },
    ],
  });

  static ModeloArquivo ler(String texto) {
    final documento = jsonDecode(texto);
    if (documento
        case {
          'formato': 'shopbud.modelo',
          'versao': int versao,
          'loja': String loja,
          'produtos': List nomes,
          'corredores': List percurso,
        }
        when versao == 1 && loja.trim().isNotEmpty) {
      final produtos = <String>[];
      for (final nome in nomes) {
        if (nome is! String || nome.trim().isEmpty) {
          throw const FormatException('Produto sem nome.');
        }
        produtos.add(nome);
      }
      final corredores = <CorredorArquivo>[];
      final posicoes = <int>{};
      final usados = <int>{};
      for (final corredor in percurso) {
        if (corredor
            case {
              'nome': String nome,
              'posicao': int posicao,
              'vinculos': List linhas,
            }
            when nome.trim().isNotEmpty &&
                posicao >= 0 &&
                posicoes.add(posicao)) {
          final vinculos = <VinculoArquivo>[];
          final posicoesLocais = <int>{}, produtosLocais = <int>{};
          for (final linha in linhas) {
            if (linha case {'produto': int ref, 'posicao': int ordem}
                when ref >= 0 &&
                    ref < produtos.length &&
                    ordem >= 0 &&
                    posicoesLocais.add(ordem) &&
                    produtosLocais.add(ref)) {
              vinculos.add((produto: ref, posicao: ordem));
              usados.add(ref);
            } else {
              throw const FormatException('Vínculo inválido ou repetido.');
            }
          }
          vinculos.sort((a, b) => a.posicao.compareTo(b.posicao));
          corredores.add((nome: nome, posicao: posicao, vinculos: vinculos));
        } else {
          throw const FormatException('Corredor inválido ou posição repetida.');
        }
      }
      if (usados.length != produtos.length) {
        throw const FormatException('Produto sem corredor.');
      }
      corredores.sort((a, b) => a.posicao.compareTo(b.posicao));
      return ModeloArquivo(loja, produtos, corredores);
    }
    throw const FormatException('Formato ou versão de modelo incompatível.');
  }
}

enum OrigemProduto { novo, catalogo, arquivo }

typedef EscolhaProduto = ({OrigemProduto origem, int? id});
const criarDistinto = (origem: OrigemProduto.novo, id: null);
