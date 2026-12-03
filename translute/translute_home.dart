// Tela inicial Translute Suporte Remoto (prototipo aprovado em 01/12/2026):
// palco escuro com brilho de farois, barra em pilula de vidro, "Este dispositivo"
// com o numero grande, sessoes em cartoes de vidro.
// Copiado para flutter/lib/ pelo translute/branding.py.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/desktop/pages/desktop_home_page.dart' show setPasswordDialog;
import 'package:flutter_hbb/models/server_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/translute_theme.dart';

const _f = TransluteTheme.font;

/// Fundo "palco": noite com brilho quente de farois embaixo e luz fria em cima.
class TransluteStage extends StatelessWidget {
  final Widget child;
  const TransluteStage({super.key, required this.child});

  static Widget _glow(Alignment at, double radius, Color c) => Positioned.fill(
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: at,
                radius: radius,
                colors: [c, c.withOpacity(0)],
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: TransluteColors.night)),
        _glow(const Alignment(0, -1.3), 1.1, const Color(0x386E8CB4)),
        _glow(const Alignment(0, 1.25), 0.95, const Color(0x47FFAA5A)),
        _glow(const Alignment(-0.7, 1.05), 0.4, const Color(0x59FFC482)),
        _glow(const Alignment(0.7, 1.05), 0.4, const Color(0x52FFC482)),
        Positioned.fill(child: child),
      ],
    );
  }
}

/// Logo branco da Translute dentro da barra de endereco.
class TransluteBarLogo extends StatelessWidget {
  const TransluteBarLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      margin: const EdgeInsets.only(right: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Image.asset('assets/logo_dark.png', height: 24, fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const SizedBox.shrink()),
    );
  }
}

/// "Este dispositivo" + numero grande + Copiar + instrucao.
class TransluteHero extends StatelessWidget {
  final ServerModel model;
  const TransluteHero({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 40, 12, 32),
      child: Column(
        children: [
          const Text(
            'Este dispositivo',
            style: TextStyle(
                fontFamily: _f,
                fontSize: 17,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.37,
                color: TransluteColors.text72),
          ),
          const SizedBox(height: 10),
          // Encolhe em janela estreita em vez de cortar.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: model.serverId,
              builder: (context, v, _) => Text(
                v.text.isEmpty ? '...' : v.text,
                maxLines: 1,
                style: const TextStyle(
                    fontFamily: _f,
                    fontSize: 72,
                    height: 1.05,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -1.4,
                    color: TransluteColors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: model.serverId.text));
              showToast('Número copiado');
            },
            style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14)),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: const Text('Copiar número'),
          ),
          const SizedBox(height: 10),
          // Acesso nao supervisionado (como no AnyDesk): define a senha permanente deste PC.
          // Com a senha, o tecnico entra com numero + senha, sem precisar de Aceitar.
          // Pede elevacao (UAC) quando instalado, igual ao "Desbloquear seguranca" do AnyDesk.
          TextButton.icon(
            onPressed: () async {
              if (bind.mainIsInstalled() && !await callMainCheckSuperUserPermission()) return;
              setPasswordDialog();
            },
            icon: const Icon(Icons.lock_open_rounded, size: 15),
            label: const Text('Acesso não supervisionado'),
          ),
          const SizedBox(height: 14),
          const Text(
            'Passe este número ao TI. Quando o técnico conectar, aparece um aviso: é só clicar em Aceitar.',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontFamily: _f,
                fontSize: 14,
                height: 1.45,
                letterSpacing: -0.22,
                color: TransluteColors.text55),
          ),
        ],
      ),
    );
  }
}
