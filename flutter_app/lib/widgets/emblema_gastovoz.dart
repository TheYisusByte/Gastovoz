import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../config/constantes.dart';

/// Emblema vectorial distintivo para GastoVoz.
/// Combina la cápsula de micrófono de estudio con ondas sonoras
/// y un anillo orbital financiero en la paleta Midnight Ember.
class EmblemaGastoVoz extends StatelessWidget {
  final double tamano;
  final bool conFondoCircular;

  const EmblemaGastoVoz({
    super.key,
    this.tamano = 120,
    this.conFondoCircular = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget emblema = CustomPaint(
      size: Size(tamano, tamano),
      painter: _PintorEmblemaGastoVoz(),
    );

    if (conFondoCircular) {
      return Container(
        width: tamano * 1.3,
        height: tamano * 1.3,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Constantes.colorTarjeta,
          border: Border.all(
            color: Constantes.colorBorde,
            width: 0.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33FBBF24),
              blurRadius: 32,
              offset: Offset(0, 8),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: emblema,
      );
    }

    return SizedBox(
      width: tamano,
      height: tamano,
      child: emblema,
    );
  }
}

class _PintorEmblemaGastoVoz extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double ancho = size.width;
    final double alto = size.height;
    final double s = ancho / 120.0;
    final Offset centro = Offset(ancho / 2, alto / 2);

    final Rect rectCompleto = Rect.fromLTWH(0, 0, ancho, alto);

    // ── Gradiente Dorado Principal ──
    final Shader shaderDorado = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFDE68A), // Dorado claro / brillo superior
        Constantes.colorPrimario, // Ember Gold #FBBF24
        Constantes.colorPrimarioOscuro, // Ember Deep #F59E0B
      ],
      stops: [0.0, 0.45, 1.0],
    ).createShader(rectCompleto);

    // ── Pinceles ──
    final Paint pincelRellenoDorado = Paint()
      ..shader = shaderDorado
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Paint pincelTrazoDorado = Paint()
      ..shader = shaderDorado
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final Paint pincelAnilloOrbital = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Constantes.colorPrimario.withValues(alpha: 0.45),
          Constantes.colorPrimarioOscuro.withValues(alpha: 0.15),
          Constantes.colorPrimario.withValues(alpha: 0.05),
        ],
      ).createShader(rectCompleto)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4 * s
      ..isAntiAlias = true;

    final Paint pincelRanura = Paint()
      ..color = Constantes.colorFondo.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * s
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // ── 1. Anillo Orbital / Aro Financiero de Precisión ──
    final double radioAnillo = 54.0 * s;
    canvas.drawCircle(centro, radioAnillo, pincelAnilloOrbital);

    // Ticks cardinales sutiles en el anillo orbital
    final Paint pincelTicks = Paint()
      ..color = Constantes.colorPrimario.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 * s
      ..strokeCap = StrokeCap.round;

    final double dTick = 5.0 * s;
    // Norte
    canvas.drawLine(
      Offset(centro.dx, centro.dy - radioAnillo - dTick / 2),
      Offset(centro.dx, centro.dy - radioAnillo + dTick / 2),
      pincelTicks,
    );
    // Sur
    canvas.drawLine(
      Offset(centro.dx, centro.dy + radioAnillo - dTick / 2),
      Offset(centro.dx, centro.dy + radioAnillo + dTick / 2),
      pincelTicks,
    );
    // Este
    canvas.drawLine(
      Offset(centro.dx + radioAnillo - dTick / 2, centro.dy),
      Offset(centro.dx + radioAnillo + dTick / 2, centro.dy),
      pincelTicks,
    );
    // Oeste
    canvas.drawLine(
      Offset(centro.dx - radioAnillo - dTick / 2, centro.dy),
      Offset(centro.dx - radioAnillo + dTick / 2, centro.dy),
      pincelTicks,
    );

    // ── 2. Ondas de Frecuencia de Voz (Barras laterales) ──
    // Lado izquierdo
    _dibujarBarraOnda(canvas, shaderDorado, 23.0 * s, centro.dy, 3.8 * s, 18.0 * s);
    _dibujarBarraOnda(canvas, shaderDorado, 32.0 * s, centro.dy, 4.0 * s, 34.0 * s);
    _dibujarBarraOnda(canvas, shaderDorado, 41.0 * s, centro.dy, 4.0 * s, 24.0 * s);

    // Lado derecho
    _dibujarBarraOnda(canvas, shaderDorado, 79.0 * s, centro.dy, 4.0 * s, 24.0 * s);
    _dibujarBarraOnda(canvas, shaderDorado, 88.0 * s, centro.dy, 4.0 * s, 34.0 * s);
    _dibujarBarraOnda(canvas, shaderDorado, 97.0 * s, centro.dy, 3.8 * s, 18.0 * s);

    // ── 3. Cápsula del Micrófono Central ──
    final double anchoCapsula = 19.0 * s;
    final double altoCapsula = 34.0 * s;
    final double topCapsula = centro.dy - 28.0 * s;

    final RRect rectCapsula = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centro.dx, topCapsula + altoCapsula / 2),
        width: anchoCapsula,
        height: altoCapsula,
      ),
      Radius.circular(anchoCapsula / 2),
    );
    canvas.drawRRect(rectCapsula, pincelRellenoDorado);

    // Detalle estilizado en la rejilla del micrófono (ranuras oscuras sutiles)
    final double yRanura1 = topCapsula + altoCapsula * 0.42;
    final double yRanura2 = topCapsula + altoCapsula * 0.58;
    final double margenRanura = 3.0 * s;

    canvas.drawLine(
      Offset(centro.dx - anchoCapsula / 2 + margenRanura, yRanura1),
      Offset(centro.dx + anchoCapsula / 2 - margenRanura, yRanura1),
      pincelRanura,
    );
    canvas.drawLine(
      Offset(centro.dx - anchoCapsula / 2 + margenRanura, yRanura2),
      Offset(centro.dx + anchoCapsula / 2 - margenRanura, yRanura2),
      pincelRanura,
    );

    // ── 4. Horquilla en U / Soporte Acústico ──
    final double radioHorquilla = 15.5 * s;
    final double cyHorquilla = topCapsula + altoCapsula * 0.58;

    final Path pathHorquilla = Path()
      ..addArc(
        Rect.fromCircle(
          center: Offset(centro.dx, cyHorquilla),
          radius: radioHorquilla,
        ),
        0.05 * math.pi,
        0.90 * math.pi,
      );
    canvas.drawPath(pathHorquilla, pincelTrazoDorado);

    // ── 5. Eje Vertical y Base Pedestal ──
    final double yInicioEje = cyHorquilla + radioHorquilla;
    final double yFinEje = yInicioEje + 11.0 * s;

    canvas.drawLine(
      Offset(centro.dx, yInicioEje),
      Offset(centro.dx, yFinEje),
      pincelTrazoDorado,
    );

    // Base del pedestal (arco / barra redondeada elegante)
    final double anchoBase = 26.0 * s;
    final double altoBase = 3.6 * s;
    final RRect rectBase = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centro.dx, yFinEje + altoBase / 2),
        width: anchoBase,
        height: altoBase,
      ),
      Radius.circular(altoBase / 2),
    );
    canvas.drawRRect(rectBase, pincelRellenoDorado);

    // ── 6. Destello de Valor Financiero (Acento Chispa) ──
    final Offset centroDestello = Offset(centro.dx + 28.0 * s, centro.dy - 26.0 * s);
    _dibujarDestello(canvas, centroDestello, 5.5 * s, shaderDorado);
  }

  void _dibujarBarraOnda(
    Canvas canvas,
    Shader shader,
    double x,
    double cy,
    double ancho,
    double alto,
  ) {
    final Paint paint = Paint()
      ..shader = shader
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(x, cy - 2.0),
        width: ancho,
        height: alto,
      ),
      Radius.circular(ancho / 2),
    );

    canvas.drawRRect(rrect, paint);
  }

  void _dibujarDestello(
    Canvas canvas,
    Offset centro,
    double radio,
    Shader shader,
  ) {
    final Paint paint = Paint()
      ..shader = shader
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Path path = Path();
    path.moveTo(centro.dx, centro.dy - radio);
    path.quadraticBezierTo(centro.dx, centro.dy, centro.dx + radio, centro.dy);
    path.quadraticBezierTo(centro.dx, centro.dy, centro.dx, centro.dy + radio);
    path.quadraticBezierTo(centro.dx, centro.dy, centro.dx - radio, centro.dy);
    path.quadraticBezierTo(centro.dx, centro.dy, centro.dx, centro.dy - radio);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
