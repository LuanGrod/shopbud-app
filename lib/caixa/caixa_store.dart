part of '../listas/listas_store.dart';

// Valores agregados podem superar o inteiro de 64 bits mesmo com entradas válidas.
// O texto decimal representa centavos exatos, também para esses totais.
const _esquemaCaixa = '''
ALTER TABLE compras ADD COLUMN origem_copiada INTEGER;
UPDATE compras SET origem_copiada=lista_origem;
ALTER TABLE compras ADD COLUMN confirmado_em INTEGER;
ALTER TABLE compras ADD COLUMN soma_centavos TEXT;
ALTER TABLE compras ADD COLUMN pago_centavos TEXT;
ALTER TABLE linhas_compra ADD COLUMN subtotal_centavos TEXT;
''';

typedef ItemDeCaixa = ({
  EtapaCompra etapa,
  LinhaCompra linha,
  BigInt? subtotal,
});
typedef RegistroDeCompra = ({
  int id,
  int? origem,
  String loja,
  DateTime confirmadoEm,
  BigInt soma,
  BigInt pago,
});

class RevisaoCaixa {
  RevisaoCaixa._(
    this.compra,
    this.loja,
    this.temOrigemVinculada,
    List<EtapaCompra> percurso,
    List<ItemDeCaixa> itens,
    List<ProdutoNovo> novos,
  ) : percurso = List.unmodifiable(percurso),
      itens = List.unmodifiable(itens),
      novos = List.unmodifiable(novos);
  final int compra;
  final String loja;
  final bool temOrigemVinculada;
  final List<EtapaCompra> percurso;
  final List<ItemDeCaixa> itens;
  final List<ProdutoNovo> novos;
  Iterable<ItemDeCaixa> get positivos =>
      itens.where((item) => item.linha.quantidadeMilesimos > 0);
  int get ausentes => positivos.where((item) => item.subtotal == null).length;
  bool get completa => positivos.isNotEmpty && ausentes == 0;
  BigInt get soma => positivos.fold(
    BigInt.zero,
    (total, item) => total + (item.subtotal ?? BigInt.zero),
  );
}

extension CaixaLocal on ListasStore {
  ResultSet _linhasNoPercurso(int compra) => _db.select(
    """SELECT l.* FROM linhas_compra l JOIN percurso_compra p ON p.id=l.corredor_id
       WHERE p.compra_id=? ORDER BY p.posicao,l.posicao""",
    [compra],
  );

  RevisaoCaixa? revisarCaixa(int compra) =>
      _transacao(() => _revisaoNaTransacao(compra), leitura: true);

  RevisaoCaixa? _revisaoNaTransacao(int compra) {
    final ativa = compraAtiva();
    if (ativa == null || ativa.id != compra) return null;
    final etapas = percursoDaCompra(compra);
    final itens = <ItemDeCaixa>[];
    final porId = {for (final etapa in etapas) etapa.id: etapa};
    for (final row in _linhasNoPercurso(compra)) {
      final linha = _lerLinha(row);
      final etapa = porId[row['corredor_id']]!;
      itens.add((
        etapa: etapa,
        linha: linha,
        subtotal: subtotalLinha(
          quantidadeMilesimos: linha.quantidadeMilesimos,
          precoCentavos: linha.precoCentavos,
          unidade: linha.unidade,
          modo: linha.modo,
        ),
      ));
    }
    final temOrigem = _db.select(
      'SELECT 1 FROM origem_etapa o JOIN percurso_compra p ON p.id=o.etapa WHERE p.compra_id=? LIMIT 1',
      [compra],
    ).isNotEmpty;
    return RevisaoCaixa._(
      compra,
      ativa.loja,
      temOrigem,
      etapas,
      itens,
      _novosParaOrigem(compra),
    );
  }

  RegistroDeCompra? registroConfirmado(int compra) {
    final r = _db.select(
      "SELECT * FROM compras WHERE id=? AND estado='finalizada'",
      [compra],
    ).firstOrNull;
    return r == null ? null : _lerRegistro(r);
  }

  RegistroDeCompra _lerRegistro(Row r) {
    return (
      id: r['id'] as int,
      origem: r['origem_copiada'] as int?,
      loja: r['loja'] as String,
      confirmadoEm: DateTime.fromMillisecondsSinceEpoch(
        r['confirmado_em'] as int,
      ),
      soma: BigInt.parse(r['soma_centavos'] as String),
      pago: BigInt.parse(r['pago_centavos'] as String),
    );
  }

  RegistroDeCompra confirmarCompra(
    RevisaoCaixa vista,
    BigInt pago, {
    bool diferencaConfirmada = false,
    EscolhaDeModelo modelo = manterModelo,
  }) {
    return _alterar(() {
      final anterior = registroConfirmado(vista.compra);
      if (anterior != null) return anterior;
      final atual = _revisaoNaTransacao(vista.compra);
      if (atual == null || !atual.completa) {
        throw const CondicaoDaCompra(
          'Inclua ao menos uma variação e informe todos os preços.',
        );
      }
      if (!listEquals(atual.itens, vista.itens) ||
          !listEquals(atual.percurso, vista.percurso)) {
        throw const CondicaoDaCompra(
          'A compra mudou. Revise os valores e confirme novamente.',
        );
      }
      if (pago.isNegative || (pago != atual.soma && !diferencaConfirmada)) {
        throw const CondicaoDaCompra(
          'Confirme o valor pago diferente da soma.',
        );
      }
      _aplicarEscolha(atual, modelo);
      _db.execute('DELETE FROM produtos_iniciais WHERE compra=?', [
        vista.compra,
      ]);
      _db.execute(
        'DELETE FROM origem_etapa WHERE etapa IN (SELECT id FROM percurso_compra WHERE compra_id=?)',
        [vista.compra],
      );
      for (final item in atual.itens) {
        if (item.linha.quantidadeMilesimos == 0) {
          _db.execute('DELETE FROM linhas_compra WHERE id=?', [item.linha.id]);
        } else {
          _db.execute(
            'UPDATE linhas_compra SET subtotal_centavos=? WHERE id=?',
            [item.subtotal.toString(), item.linha.id],
          );
        }
      }
      _db.execute(
        """UPDATE compras SET estado='finalizada',lista_origem=NULL,confirmado_em=?,
        soma_centavos=?,pago_centavos=? WHERE id=? AND estado='ativa'""",
        [
          DateTime.now().millisecondsSinceEpoch,
          atual.soma.toString(),
          pago.toString(),
          vista.compra,
        ],
      );
      return registroConfirmado(vista.compra)!;
    });
  }
}
