import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Capa ilustrada usada na coleção de listas e no guia de primeira abertura.
class Capa extends StatelessWidget {
  const Capa({super.key, required this.titulo, required this.detalhe});
  final String titulo, detalhe;
  @override
  Widget build(BuildContext context) {
    final ampliado = MediaQuery.textScalerOf(context).scale(16) > 23;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xff124935), Color(0xff226749), Color(0xff62b988)],
        ),
      ),
      child: Stack(
        children: [
          if (!ampliado)
            const Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: .40,
                  heightFactor: 1,
                  child: CustomPaint(painter: _Citrus()),
                ),
              ),
            ),
          FractionallySizedBox(
            widthFactor: ampliado ? 1 : .62,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.05,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    detalhe,
                    style: const TextStyle(
                      color: Color(0xfff3fff7),
                      fontSize: 15,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Ilustração original de citrinos. As elipses atravessam o plano da fruta
// para dar profundidade à capa sem carregar recursos de rede.
class _Citrus extends CustomPainter {
  const _Citrus();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width * .47, size.height * .52);
    final escala = math.min(size.width / 118, size.height / 146);
    canvas.scale(escala);
    final aro = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = const Color(0x90ddffdc);
    canvas.rotate(-.35);
    final orbita = Rect.fromCenter(center: Offset.zero, width: 150, height: 60);
    canvas.drawOval(orbita, aro);
    void esfera(Offset centro, double raio, List<Color> cores) {
      final rect = Rect.fromCircle(center: centro, radius: raio);
      canvas.drawCircle(
        centro,
        raio,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-.45, -.55),
            radius: .95,
            colors: cores,
          ).createShader(rect),
      );
      canvas.drawCircle(centro, raio, aro);
      canvas.drawArc(
        rect.deflate(4),
        3.65,
        1.04,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.6
          ..color = const Color(0xcaffffed),
      );
    }

    esfera(const Offset(19, -24), 27, const [
      Color(0xffd8ffac),
      Color(0xff79c94a),
      Color(0xff307243),
    ]);
    esfera(const Offset(-8, 9), 39, const [
      Color(0xffffedb0),
      Color(0xffffaa46),
      Color(0xffdd651e),
      Color(0xffac4317),
    ]);
    final folha = Path()
      ..moveTo(0, -26)
      ..quadraticBezierTo(-1, -52, 25, -53)
      ..quadraticBezierTo(20, -32, 0, -26);
    canvas.drawPath(
      folha,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xff296c39), Color(0xffc4f688)],
        ).createShader(folha.getBounds()),
    );
    canvas.drawArc(orbita, 0, math.pi, false, aro);
    esfera(const Offset(42, 40), 7, const [
      Color(0xfff0ffde),
      Color(0xff71bb84),
    ]);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Citrus oldDelegate) => false;
}
