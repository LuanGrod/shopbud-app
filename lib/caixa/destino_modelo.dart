import 'package:material_ui/material_ui.dart';

import '../listas/listas_store.dart';

class DestinoModelo extends StatelessWidget {
  const DestinoModelo({
    super.key,
    required this.revisao,
    required this.escolha,
    required this.alterar,
  });
  final RevisaoCaixa revisao;
  final EscolhaDeModelo escolha;
  final ValueChanged<EscolhaDeModelo> alterar;

  @override
  Widget build(BuildContext context) {
    final repeticoes = <String, int>{};
    for (final v in revisao.novos) {
      repeticoes.update(v.nome, (n) => n + 1, ifAbsent: () => 1);
    }
    return ExpansionTile(
      title: const Text('Reaproveitar lista'),
      subtitle: Text(switch (escolha.destino) {
        DestinoDoModelo.manter => 'Manter a lista original',
        DestinoDoModelo.incorporar => 'Incorporar produtos selecionados',
        DestinoDoModelo.criar => 'Criar lista com os comprados',
      }),
      children: [
        RadioGroup<DestinoDoModelo>(
          groupValue: escolha.destino,
          onChanged: (v) {
            if (v != null) {
              alterar((destino: v, selecionados: <ChaveDeVinculo>{}, loja: ''));
            }
          },
          child: Column(
            children: [
              const RadioListTile(
                value: DestinoDoModelo.manter,
                title: Text('Preservar modelo'),
              ),
              if (revisao.novos.isNotEmpty ||
                  escolha.destino == DestinoDoModelo.incorporar)
                const RadioListTile(
                  value: DestinoDoModelo.incorporar,
                  title: Text('Escolher produtos novos'),
                ),
              const RadioListTile(
                value: DestinoDoModelo.criar,
                title: Text('Criar outra lista'),
              ),
            ],
          ),
        ),
        if (!revisao.temOrigemVinculada)
          const Text(
            'Os corredores de origem estão indisponíveis. Você pode criar outra lista ou concluir sem alterar os modelos.',
          ),
        if (escolha.destino == DestinoDoModelo.incorporar &&
            escolha.selecionados.isEmpty)
          const Text('Selecione um produto novo ou escolha outra opção.'),
        if (escolha.destino == DestinoDoModelo.incorporar)
          for (final novo in revisao.novos)
            CheckboxListTile(
              title: Text(novo.nome),
              subtitle: Text(
                repeticoes[novo.nome]! > 1
                    ? '${novo.corredor} · etapa ${revisao.percurso.indexWhere((e) => e.id == novo.chave.etapa) + 1} · Cadastro ${novo.chave.produto}'
                    : novo.corredor,
              ),
              value: escolha.selecionados.contains(novo.chave),
              onChanged: (v) {
                final selecionados = {...escolha.selecionados};
                if (v == true) {
                  selecionados.add(novo.chave);
                } else {
                  selecionados.remove(novo.chave);
                }
                alterar((
                  destino: escolha.destino,
                  selecionados: selecionados,
                  loja: '',
                ));
              },
            ),
        if (escolha.destino == DestinoDoModelo.criar)
          TextFormField(
            initialValue: escolha.loja,
            decoration: const InputDecoration(labelText: 'Loja da nova lista'),
            onChanged: (v) => alterar((
              destino: escolha.destino,
              selecionados: escolha.selecionados,
              loja: v,
            )),
          ),
      ],
    );
  }
}
