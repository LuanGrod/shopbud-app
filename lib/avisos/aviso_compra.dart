import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../compra/compra_page.dart';
import '../listas/listas_store.dart';

/// SQLite decide qual compra pode ser aberta, inclusive após um toque atrasado.
class AvisosDaCompra extends StatefulWidget {
  const AvisosDaCompra({
    super.key,
    required this.store,
    required this.navigator,
    required this.child,
  });
  final ListasStore store;
  final GlobalKey<NavigatorState> navigator;
  final Widget child;

  @override
  State<AvisosDaCompra> createState() => _AvisosDaCompraState();
}

class _AvisosDaCompraState extends State<AvisosDaCompra>
    with WidgetsBindingObserver {
  static const canal = MethodChannel('shopbud/aviso');
  int? ultimaCompra;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.store.addListener(_alteracao);
    canal.setMethodCallHandler((chamada) async {
      if (chamada.method == 'verificarToque') await _toque();
      if (chamada.method == 'reconciliar') await _sincronizar(forcar: true);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reconciliar();
    });
  }

  void _reconciliar() {
    unawaited(_sincronizar(forcar: true));
    unawaited(_toque());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) _reconciliar();
  }

  void _alteracao() => unawaited(_sincronizar());

  Future<void> _sincronizar({bool forcar = false}) async {
    final ativa = widget.store.compraAtiva();
    if (!forcar && ultimaCompra == ativa?.id) return;
    ultimaCompra = ativa?.id;
    try {
      await canal.invokeMethod<void>('sincronizar', {
        'id': ativa?.id,
        'loja': ativa?.loja,
      });
    } on MissingPluginException {
      // Ambiente sem integração Android.
    } on PlatformException {
      // A reconciliação tenta novamente quando o aplicativo volta ao primeiro plano.
    }
  }

  Future<void> _toque() async {
    try {
      final id = await canal.invokeMethod<int>('consumirToque');
      if (!mounted || id == null || widget.store.compraAtiva()?.id != id) {
        return;
      }
      widget.navigator.currentState?.pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => CompraPage(store: widget.store, compra: id),
        ),
        (route) => route.isFirst,
      );
    } on MissingPluginException {
      // A retomada pela home está sempre disponível.
    } on PlatformException {
      // A falha de entrega do toque não altera a compra.
    }
  }

  @override
  void dispose() {
    canal.setMethodCallHandler(null);
    widget.store.removeListener(_alteracao);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
