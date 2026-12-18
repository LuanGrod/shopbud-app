import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';

class BotaoDitarNome extends StatelessWidget {
  const BotaoDitarNome({super.key, required this.aplicar});
  final ValueChanged<String> aplicar;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Ditar nome',
    icon: const Icon(Icons.mic_outlined),
    onPressed: () async {
      final texto = await showDialog<String>(
        context: context,
        builder: (_) => const _CapturarNome(),
      );
      if (context.mounted && texto != null) aplicar(texto);
    },
  );
}

enum _Etapa { preparar, ouvir, transcrever, erro }

class _CapturarNome extends StatefulWidget {
  const _CapturarNome();

  @override
  State<_CapturarNome> createState() => _CapturarNomeState();
}

class _CapturarNomeState extends State<_CapturarNome>
    with WidgetsBindingObserver {
  final gravador = AudioRecorder();
  final audio = BytesBuilder(copy: true);
  StreamSubscription<Uint8List>? assinatura;
  Timer? prazo;
  var etapa = _Etapa.preparar;
  String mensagem = '';
  bool get aberto => mounted && ModalRoute.of(context)?.isCurrent == true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => iniciar());
  }

  Future<void> iniciar() async {
    if (!aberto) return;
    try {
      final permitido = await gravador.hasPermission();
      if (!aberto) return;
      if (!permitido) {
        falhar('Microfone sem permissão. Você pode digitar o nome.');
        return;
      }
      final stream = await gravador.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );
      if (!aberto) return;
      assinatura = stream.listen(
        audio.add,
        onError: (_) {
          falhar('A captura foi interrompida. Você pode digitar o nome.');
        },
      );
      setState(() => etapa = _Etapa.ouvir);
      prazo = Timer(const Duration(seconds: 12), concluir);
    } on Exception {
      falhar('Microfone indisponível. Você pode digitar o nome.');
    }
  }

  Future<void> concluir() async {
    if (!aberto || etapa != _Etapa.ouvir) return;
    prazo?.cancel();
    setState(() => etapa = _Etapa.transcrever);
    try {
      await gravador.stop();
      if (!aberto || etapa != _Etapa.transcrever) return;
      final texto = await const MethodChannel('shopbud/ditado')
          .invokeMethod<String>('transcrever', audio.takeBytes());
      if (!aberto) return;
      if (texto == null || texto.trim().isEmpty) {
        falhar('Nenhuma fala reconhecida. Tente novamente ou digite o nome.');
      } else {
        Navigator.pop(context, texto.trim());
      }
    } on Exception {
      falhar('Não foi possível transcrever. Você pode digitar o nome.');
    }
  }

  void falhar(String descricao) {
    if (!aberto) return;
    prazo?.cancel();
    if (etapa == _Etapa.ouvir) unawaited(gravador.cancel());
    setState(() {
      etapa = _Etapa.erro;
      mensagem = descricao;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && aberto) Navigator.pop(context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    prazo?.cancel();
    assinatura?.cancel();
    gravador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Ditar nome'),
    content: Text(switch (etapa) {
      _Etapa.preparar => 'Preparando o microfone…',
      _Etapa.ouvir => 'Fale o nome e toque em Concluir.',
      _Etapa.transcrever => 'Transcrevendo no aparelho…',
      _Etapa.erro => mensagem,
    }),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(etapa == _Etapa.erro ? 'Digitar' : 'Cancelar'),
      ),
      if (etapa == _Etapa.ouvir)
        FilledButton(onPressed: concluir, child: const Text('Concluir')),
    ],
  );
}
