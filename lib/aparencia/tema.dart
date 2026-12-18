import 'package:material_ui/material_ui.dart';

ThemeData temaShopbud(Brightness brilho) {
  final escuro = brilho == Brightness.dark;
  final fundo = escuro ? const Color(0xff10281f) : const Color(0xffedfaf1);
  final texto = escuro ? const Color(0xffedfaf1) : const Color(0xff16352b);
  final cores =
      ColorScheme.fromSeed(
        seedColor: const Color(0xff176348),
        brightness: brilho,
      ).copyWith(
        primary: escuro ? const Color(0xff8ce4b4) : const Color(0xff176348),
        onPrimary: escuro ? const Color(0xff10281f) : Colors.white,
        secondary: escuro ? const Color(0xffffb277) : const Color(0xffa94408),
        onSecondary: escuro ? const Color(0xff302012) : Colors.white,
        surface: fundo,
        onSurface: texto,
      );
  return ThemeData(
    colorScheme: cores,
    focusColor: cores.secondary.withValues(alpha: .22),
    scaffoldBackgroundColor: fundo,
    appBarTheme: AppBarThemeData(
      backgroundColor: fundo,
      foregroundColor: texto,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: cores.primary,
      foregroundColor: cores.onPrimary,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: cores.primary,
      textColor: texto,
    ),
    inputDecorationTheme: const InputDecorationThemeData(
      border: OutlineInputBorder(),
    ),
  );
}

/// Camadas de luz e reflexo sob o conteúdo, sem aplicar desfoque ao texto.
class FundoVidro extends StatelessWidget {
  const FundoVidro({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: escuro
              ? const [Color(0xff194836), Color(0xff10281f), Color(0xff27362a)]
              : const [Color(0xffcbead6), Color(0xffedfaf1), Color(0xfff9efdc)],
        ),
      ),
      child: CustomPaint(painter: _Ondas(escuro), child: child),
    );
  }
}

class _Ondas extends CustomPainter {
  const _Ondas(this.escuro);
  final bool escuro;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final borda = Path()
      ..moveTo(-.1 * w, .92 * h)
      ..cubicTo(.24 * w, .68 * h, .48 * w, 1.03 * h, 1.1 * w, .62 * h);
    final faixa = Path.from(borda)
      ..lineTo(1.1 * w, .82 * h)
      ..cubicTo(.50 * w, 1.01 * h, .22 * w, .82 * h, -.10 * w, 1.05 * h)
      ..close();
    canvas.drawPath(
      faixa,
      Paint()
        ..shader = LinearGradient(
          colors: escuro
              ? const [Color(0x182fcba3), Color(0x2464dbab), Color(0x0effc99d)]
              : const [Color(0x24ffffff), Color(0x4cb2dec1), Color(0x2df8c291)],
        ).createShader(faixa.getBounds()),
    );
    canvas.drawPath(
      borda,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: escuro ? .10 : .6),
    );
  }

  @override
  bool shouldRepaint(_Ondas oldDelegate) => escuro != oldDelegate.escuro;
}

class PainelVidro extends StatelessWidget {
  const PainelVidro({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 5, 16, 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: escuro
              ? const [Color(0xef345547), Color(0xef213d31)]
              : const [Color(0xfaffffff), Color(0xbbf4fff8)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: escuro ? .23 : .9),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

class CabecalhoVidro extends StatelessWidget {
  const CabecalhoVidro({super.key});
  @override
  Widget build(BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: escuro
              ? const [Color(0xff254b39), Color(0xff10281f)]
              : const [Color(0xfffbfff6), Color(0xffe2f4e7)],
        ),
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: .24),
          ),
        ),
      ),
    );
  }
}
