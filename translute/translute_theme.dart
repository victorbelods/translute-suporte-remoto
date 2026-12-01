// Tema Translute Suporte Remoto, baseado no DESIGN.md (estilo "galeria branca"):
// superficies brancas e #f5f5f7, texto #1d1d1f, um unico azul (#0071e3) para
// acoes, controles em pilula, cantos de 20-28px e nenhuma sombra.
// Copiado para flutter/lib/ pelo translute/branding.py; aplicado sobre o tema
// claro original do RustDesk (MyTheme.lightTheme).
import 'package:flutter/material.dart';

class TransluteColors {
  static const white = Color(0xFFFFFFFF); // Gallery White - fundo principal
  static const mist = Color(0xFFF5F5F7); // Studio Mist - faixas, campos
  static const frost = Color(0xFFFAFAFC); // Paper Frost - menus abertos
  static const hairline = Color(0xFFD6D6D6); // Hairline Silver - divisorias 1px
  static const controlGray = Color(0xFFE6E6E8); // Control Gray - hover, desabilitado
  static const ink = Color(0xFF1D1D1F); // Ink - texto principal
  static const slate = Color(0xFF707070); // Slate - texto secundario
  static const steel = Color(0xFF86868B); // Steel - contornos de controle
  static const linkBlue = Color(0xFF0066CC); // links e botoes de texto
  static const actionBlue = Color(0xFF0071E3); // botao principal (pilula)
}

class TransluteTheme {
  static const String font = 'Inter';

  static TextStyle? _t(TextStyle? s, double tracking, {Color? color}) {
    if (s == null) return null;
    return s.copyWith(fontFamily: font, letterSpacing: tracking, color: color ?? s.color);
  }

  static TextTheme _text(TextTheme base) {
    final b = base.apply(
        fontFamily: font,
        bodyColor: TransluteColors.ink,
        displayColor: TransluteColors.ink);
    // Tracking levemente negativo, como no SF Pro Text do DESIGN.md.
    return b.copyWith(
      titleLarge: _t(b.titleLarge, -0.3)?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: _t(b.titleMedium, -0.25),
      titleSmall: _t(b.titleSmall, -0.22),
      bodyLarge: _t(b.bodyLarge, -0.3),
      bodyMedium: _t(b.bodyMedium, -0.22),
      bodySmall: _t(b.bodySmall, -0.12, color: TransluteColors.slate),
      labelLarge: _t(b.labelLarge, -0.12, color: TransluteColors.linkBlue),
    );
  }

  static ThemeData light(ThemeData base, List<ThemeExtension<dynamic>> extensions) {
    const pill = StadiumBorder();
    final text = _text(base.textTheme);
    return base.copyWith(
      scaffoldBackgroundColor: TransluteColors.white,
      canvasColor: TransluteColors.white,
      cardColor: TransluteColors.mist,
      dialogBackgroundColor: TransluteColors.white,
      hoverColor: TransluteColors.mist,
      dividerColor: TransluteColors.hairline,
      hintColor: TransluteColors.steel,
      textTheme: text,
      primaryTextTheme: _text(base.primaryTextTheme),
      colorScheme: base.colorScheme.copyWith(
        primary: TransluteColors.actionBlue,
        secondary: TransluteColors.actionBlue,
        background: TransluteColors.mist,
        surface: TransluteColors.white,
        onSurface: TransluteColors.ink,
      ),
      // Pilula azul so para a acao principal; sem sombra.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: TransluteColors.actionBlue,
          foregroundColor: TransluteColors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: pill,
          textStyle: const TextStyle(
              fontFamily: font, fontSize: 13, letterSpacing: -0.12),
        ),
      ),
      // Pilula contornada para acoes secundarias, sem preenchimento colorido.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: TransluteColors.ink,
          side: const BorderSide(color: TransluteColors.steel, width: 1),
          shape: pill,
          textStyle: const TextStyle(
              fontFamily: font, fontSize: 13, letterSpacing: -0.12),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: TransluteColors.linkBlue,
          splashFactory: NoSplash.splashFactory,
          shape: pill,
        ),
      ),
      // Campos em pilula branca com contorno fino; foco com contorno azul de 1px.
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: TransluteColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(980),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(980),
          borderSide: const BorderSide(color: TransluteColors.controlGray),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(980),
          borderSide: const BorderSide(color: TransluteColors.actionBlue),
        ),
        hintStyle: const TextStyle(
            fontFamily: font, color: TransluteColors.steel, letterSpacing: -0.22),
      ),
      // Dialogos: cartao branco de 28px, contorno fino, sem sombra.
      dialogTheme: const DialogTheme(
        elevation: 0,
        backgroundColor: TransluteColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
          side: BorderSide(color: TransluteColors.hairline, width: 1),
        ),
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: TransluteColors.frost,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: TransluteColors.controlGray, width: 1),
        ),
      ),
      tooltipTheme: base.tooltipTheme.copyWith(
        decoration: BoxDecoration(
          color: TransluteColors.ink,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: const TextStyle(
            fontFamily: font, fontSize: 12, color: TransluteColors.white),
      ),
      extensions: extensions,
    );
  }
}
