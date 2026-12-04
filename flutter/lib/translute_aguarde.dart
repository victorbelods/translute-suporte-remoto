// Aviso "TI trabalhando" (Suporte TI / Translute).
//
// O tecnico liga/desliga pelo menu da sessao; o comando vai pelo canal de chat com um
// marcador invisivel, e o painel de conexao (canto da tela do usuario) mostra um aviso
// pequeno e animado, sem cobrir a tela. Nao aparece como mensagem de chat.
import 'package:flutter/material.dart';

const String kTiAguardeMarker = '⁣TI_AGUARDE:';

/// Lado do usuario (painel de conexao): aviso ligado?
final ValueNotifier<bool> tiAguarde = ValueNotifier<bool>(false);

/// Lado do tecnico: estado do aviso por sessao (id do computador remoto).
final Map<String, bool> tiAguardeTecnico = {};

bool isTiAguardeMsg(String text) => text.startsWith(kTiAguardeMarker);

String tiAguardeMsg(bool ligado) => kTiAguardeMarker + (ligado ? '1' : '0');

class TiAguardeBanner extends StatefulWidget {
  const TiAguardeBanner({Key? key}) : super(key: key);

  @override
  State<TiAguardeBanner> createState() => _TiAguardeBannerState();
}

class _TiAguardeBannerState extends State<TiAguardeBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: tiAguarde,
      builder: (context, ligado, _) => AnimatedSize(
        duration: const Duration(milliseconds: 250),
        child: !ligado
            ? const SizedBox(width: double.infinity, height: 0)
            : Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF0071E3), Color(0xFF00A3FF)]),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    RotationTransition(
                      turns: _anim,
                      child: const Icon(Icons.settings,
                          color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedBuilder(
                            animation: _anim,
                            builder: (_, __) {
                              final pontos =
                                  '.' * (1 + (_anim.value * 3).floor() % 3);
                              return Text('TI trabalhando$pontos',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600));
                            },
                          ),
                          const SizedBox(height: 2),
                          const Text(
                              'Mesmo sem mudança na tela, estamos mexendo no seu computador. '
                              'Por favor, aguarde e não use o mouse e o teclado.',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 11.5)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
