import '../compra/precos.dart';
import 'historico_page.dart';
import 'referencias.dart';

String rotuloHistorico(
  String titulo,
  PrecoHistorico registro,
  String unidade,
) =>
    '$titulo · ${moeda(registro.preco.centavos)}/$unidade · ${registro.loja} · ${dataHistorica(registro.data)}';

String compararComMenor(PrecoExato atual, PrecoExato menor, String unidade) {
  final ordem = atual.compareTo(menor);
  if (ordem == 0) return 'Igual ao menor preço anterior';
  final dif = atual.diferencaCentavos(menor);
  final valor = dif == BigInt.zero ? 'Menos de R\$ 0,01' : moeda(dif);
  return '$valor ${ordem < 0 ? 'abaixo' : 'acima'} do menor preço por $unidade';
}
