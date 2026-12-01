// Destaque "Este dispositivo" da tela inicial (Translute Suporte Remoto).
// Layout no estilo AnyDesk (uma coluna, numero em destaque no topo) com o
// acabamento do DESIGN.md: branco, texto Ink, numero 40px/600, pilula sem sombra.
// Copiado para flutter/lib/ pelo translute/branding.py.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:flutter_hbb/translute_theme.dart';

const _f = TransluteTheme.font;

class TransluteHero extends StatelessWidget {
  final ServerModel model;
  const TransluteHero({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 28, 12, 24),
      child: Column(
        children: [
          // Linha principal; encolhe em janela estreita em vez de cortar.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Este dispositivo',
                  style: TextStyle(
                      fontFamily: _f,
                      fontSize: 17,
                      letterSpacing: -0.37,
                      color: TransluteColors.ink),
                ),
                const SizedBox(width: 20),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: model.serverId,
                  builder: (context, v, _) => Text(
                    v.text.isEmpty ? '...' : v.text,
                    maxLines: 1,
                    style: const TextStyle(
                        fontFamily: _f,
                        fontSize: 40,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.8,
                        color: TransluteColors.ink),
                  ),
                ),
                const SizedBox(width: 20),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(
                        ClipboardData(text: model.serverId.text));
                    showToast('Número copiado');
                  },
                  icon: const Icon(Icons.copy_rounded, size: 15),
                  label: const Text('Copiar'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Passe este número ao TI. Quando o técnico conectar, clique em Aceitar.',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontFamily: _f,
                fontSize: 14,
                letterSpacing: -0.22,
                color: TransluteColors.slate),
          ),
        ],
      ),
    );
  }
}
