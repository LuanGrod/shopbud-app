import 'dart:convert';

typedef VinculoArquivo = ({int produto, int posicao});
typedef CorredorArquivo = ({
  String nome,
  int posicao,
  List<VinculoArquivo> vinculos,
});

/// A referência a um produto é seu índice no vetor do próprio documento.
class ModeloArquivo {
  ModeloArquivo(String loja, List<String> nomes, List<CorredorArquivo> percurso)
    : loja = loja.trim(),
      produtos = List.unmodifiable(nomes.map((p) => p.trim())),
      corredores = List.unmodifiable(
        <CorredorArquivo>[
          for (final c in percurso)
            (
              nome: c.nome.trim(),
              posicao: c.posicao,
              vinculos: List<VinculoArquivo>.unmodifiable(
                c.vinculos.toList()
                  ..sort((a, b) => a.posicao.compareTo(b.posicao)),
              ),
            ),
        ]..sort((a, b) => a.posicao.compareTo(b.posicao)),
      ) {
    if (this.loja.isEmpty || produtos.any((p) => p.isEmpty)) {
      throw const FormatException('Nome vazio.');
    }
    final posicoes = <int>{}, usados = <int>{};
    for (final c in corredores) {
      if (c.nome.isEmpty || c.posicao < 0 || !posicoes.add(c.posicao)) {
        throw const FormatException('Corredor inválido.');
      }
      final locais = <int>{}, ordem = <int>{};
      for (final v in c.vinculos) {
        if (v.produto < 0 ||
            v.produto >= produtos.length ||
            v.posicao < 0 ||
            !ordem.add(v.posicao) ||
            !locais.add(v.produto)) {
          throw const FormatException('Vínculo inválido ou repetido.');
        }
        usados.add(v.produto);
      }
    }
    if (usados.length != produtos.length) {
      throw const FormatException('Produto sem corredor.');
    }
  }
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
      if (!nomes.every((nome) => nome is String)) {
        throw const FormatException('Produto inválido.');
      }
      return ModeloArquivo(
        loja,
        nomes.cast<String>(),
        percurso.map(_lerCorredor).toList(),
      );
    }
    throw const FormatException('Formato ou versão de modelo incompatível.');
  }

  static CorredorArquivo _lerCorredor(dynamic valor) {
    if (valor case {
      'nome': String nome,
      'posicao': int posicao,
      'vinculos': List linhas,
    }) {
      return (
        nome: nome,
        posicao: posicao,
        vinculos: linhas.map(_lerVinculo).toList(),
      );
    }
    throw const FormatException('Corredor inválido.');
  }

  static VinculoArquivo _lerVinculo(dynamic valor) {
    if (valor case {'produto': int produto, 'posicao': int posicao}) {
      return (produto: produto, posicao: posicao);
    }
    throw const FormatException('Vínculo inválido.');
  }
}

enum OrigemProduto { novo, catalogo, arquivo }

typedef EscolhaProduto = ({OrigemProduto origem, int? id});
const criarDistinto = (origem: OrigemProduto.novo, id: null);
