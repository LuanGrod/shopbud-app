import 'dart:io';

import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _liberacao = Future.value();

Future<String?> fotografarEtiqueta(BuildContext context) async {
  final rota = MaterialPageRoute<String>(
    builder: (_) => const _CameraEtiqueta(),
  );
  final texto = await Navigator.of(context).push(rota);
  await rota.completed;
  return texto;
}

/// O widget permanece montado por alguns frames após a pessoa tocar em Voltar.
void devolverTextoDaCamera(BuildContext context, String texto) {
  if (context.mounted && ModalRoute.of(context)?.isCurrent == true) {
    Navigator.pop(context, texto);
  }
}

class _CameraEtiqueta extends StatefulWidget {
  const _CameraEtiqueta();
  @override
  State<_CameraEtiqueta> createState() => _CameraEtiquetaState();
}

class _CameraEtiquetaState extends State<_CameraEtiqueta>
    with WidgetsBindingObserver {
  CameraController? camera;
  bool pronta = false;
  bool lendo = false;
  bool interrompida = false;
  String? erro;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    abrir();
  }

  Future<void> abrir() async {
    try {
      await _liberacao;
      if (!mounted || interrompida) return;
      final cameras = await availableCameras();
      if (!mounted || interrompida) return;
      if (cameras.isEmpty) throw StateError('Sem câmera');
      final traseira = cameras
          .where((c) => c.lensDirection == CameraLensDirection.back)
          .firstOrNull;
      final controle = CameraController(
        traseira ?? cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      camera = controle;
      await controle.initialize();
      if (mounted && !interrompida) setState(() => pronta = true);
    } on CameraException catch (e) {
      falhar(
        e.code.startsWith('CameraAccessDenied')
            ? 'A câmera precisa de permissão. Você pode digitar o preço.'
            : 'Câmera indisponível. Você pode digitar o preço.',
      );
    } catch (_) {
      falhar('Câmera indisponível. Você pode digitar o preço.');
    }
  }

  void falhar(String mensagem) {
    if (mounted && !interrompida) setState(() => erro = mensagem);
  }

  Future<void> ler() async {
    if (!pronta || lendo || interrompida) return;
    setState(() => lendo = true);
    try {
      final foto = await camera!.takePicture();
      final arquivo = File(foto.path);
      try {
        if (!mounted || interrompida) return;
        final motor = TextRecognizer(script: TextRecognitionScript.latin);
        try {
          final texto = await motor.processImage(InputImage.fromFile(arquivo));
          if (mounted && !interrompida) {
            devolverTextoDaCamera(context, texto.text);
          }
        } finally {
          await motor.close();
        }
      } finally {
        if (await arquivo.exists()) await arquivo.delete();
      }
    } catch (_) {
      falhar('Falha na leitura. Volte e digite o preço.');
    }
  }

  void liberar() {
    final antiga = camera;
    camera = null;
    if (antiga != null) {
      _liberacao = antiga.dispose().catchError((Object erro) {
        debugPrint('Não foi possível liberar a câmera: ${erro.runtimeType}');
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && !interrompida) {
      setState(() {
        interrompida = true;
        pronta = false;
        erro = 'Leitura interrompida. Volte para o preço.';
      });
      liberar();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    liberar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ler etiqueta')),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: erro != null
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(erro!),
                    )
                  : pronta
                  ? CameraPreview(camera!)
                  : const CircularProgressIndicator(),
            ),
          ),
          if (erro != null)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Voltar ao preço'),
            )
          else
            Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton.icon(
                onPressed: pronta && !lendo ? ler : null,
                icon: const Icon(Icons.camera_alt),
                label: Text(lendo ? 'Lendo etiqueta…' : 'Fotografar preço'),
              ),
            ),
        ],
      ),
    ),
  );
}
