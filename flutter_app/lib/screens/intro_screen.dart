import 'dart:async';

import 'package:flutter/material.dart';

import '../config/constantes.dart';
import '../main_screen.dart';
import '../widgets/emblema_gastovoz.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controlador;
  late final Animation<double> _opacidadIcono;
  late final Animation<double> _escalaIcono;
  late final Animation<double> _glowIcono;
  late final Animation<double> _opacidadTitulo;
  late final Animation<Offset> _deslizamientoTitulo;
  late final Animation<double> _opacidadCredito;
  late final Animation<double> _opacidadFadeOut;

  Timer? _timerNavegacion;

  static const Duration _duracionTotal = Duration(milliseconds: 3500);

  @override
  void initState() {
    super.initState();
    _controlador = AnimationController(
      vsync: this,
      duration: _duracionTotal,
    );

    // Fase 1: Aparición del icono (0–0.15)
    _opacidadIcono = CurvedAnimation(
      parent: _controlador,
      curve: const Interval(0.0, 0.15, curve: Curves.easeOut),
    );

    // Fase 1: Respiración del icono (escala pulsante 0.8 → 1.05)
    _escalaIcono = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.05), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 0.8), weight: 50),
    ]).animate(
      CurvedAnimation(
        parent: _controlador,
        curve: const Interval(0.0, 0.85, curve: Curves.easeInOut),
      ),
    );

    // Fase 1: Glow dorado pulsante
    _glowIcono = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 50),
    ]).animate(
      CurvedAnimation(
        parent: _controlador,
        curve: const Interval(0.0, 0.85, curve: Curves.easeInOut),
      ),
    );

    // Fase 1: Título aparece (0.15–0.4)
    _opacidadTitulo = CurvedAnimation(
      parent: _controlador,
      curve: const Interval(0.15, 0.4, curve: Curves.easeOut),
    );
    _deslizamientoTitulo = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controlador,
        curve: const Interval(0.15, 0.4, curve: Curves.easeOutCubic),
      ),
    );

    // Fase 1: Crédito aparece (0.35–0.55)
    _opacidadCredito = CurvedAnimation(
      parent: _controlador,
      curve: const Interval(0.35, 0.55, curve: Curves.easeOut),
    );

    // Fase 2: Fade-out global (0.85–1.0)
    _opacidadFadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controlador,
        curve: const Interval(0.85, 1.0, curve: Curves.easeIn),
      ),
    );

    _iniciarSecuencia();
  }

  Future<void> _iniciarSecuencia() async {
    _controlador.repeat(reverse: true);

    _timerNavegacion = Timer(_duracionTotal, _navegarAMain);
  }

  void _navegarAMain() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  @override
  void dispose() {
    _timerNavegacion?.cancel();
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controlador,
        builder: (context, child) {
          return Opacity(
            opacity: _opacidadFadeOut.value,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Constantes.colorFondo, Constantes.colorFondoSuperior],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 3),
                   // Emblema vectorial GastoVoz con glow
                   FadeTransition(
                     opacity: _opacidadIcono,
                     child: ScaleTransition(
                       scale: _escalaIcono,
                       child: Container(
                         decoration: BoxDecoration(
                           shape: BoxShape.circle,
                           boxShadow: [
                             BoxShadow(
                               color: Constantes.colorPrimario
                                   .withValues(alpha: 0.3 * _glowIcono.value),
                               blurRadius: 48,
                               spreadRadius: 8,
                             ),
                           ],
                         ),
                         child: const EmblemaGastoVoz(tamano: 104),
                       ),
                     ),
                   ),
                  const SizedBox(height: 40),
                  // Título "GastoVoz"
                  FadeTransition(
                    opacity: _opacidadTitulo,
                    child: SlideTransition(
                      position: _deslizamientoTitulo,
                      child: const Text(
                        'GastoVoz',
                        style: TextStyle(
                          fontFamily: Constantes.nombreFuenteSplatink,
                          fontSize: 44,
                          fontWeight: FontWeight.w700,
                          color: Constantes.colorTextoPrimario,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(flex: 3),
                  // Crédito "by YisusByte"
                  FadeTransition(
                    opacity: _opacidadCredito,
                    child: const Padding(
                      padding: EdgeInsets.only(bottom: 48),
                      child: Text(
                        'by YisusByte',
                        style: TextStyle(
                          fontFamily: Constantes.nombreFuenteSplatink,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Constantes.colorTextoTerciario,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
