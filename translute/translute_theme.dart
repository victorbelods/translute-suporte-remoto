// Tema Translute Suporte Remoto.
// Escuro (o que o app usa): "palco" #07090d com brilho de farois, vidro translucido,
// texto #f5f5f7, um unico azul (#0071e3) para acoes, pilulas, cantos 20-28px.
// Claro: base do DESIGN.md (galeria branca), mantido para referencia.
// Copiado para flutter/lib/ pelo translute/branding.py; aplicado sobre os temas
// originais do RustDesk (MyTheme.lightTheme / MyTheme.darkTheme).
import 'package:flutter/material.dart';

class TransluteColors {
  // Claro (DESIGN.md)
  static const white = Color(0xFFFFFFFF);
  static const mist = Color(0xFFF5F5F7);
  static const frost = Color(0xFFFAFAFC);
  static const hairline = Color(0xFFD6D6D6);
  static const controlGray = Color(0xFFE6E6E8);
  static const ink = Color(0xFF1D1D1F);
  static const slate = Color(0xFF707070);
  static const steel = Color(0xFF86868B);
  static const linkBlue = Color(0xFF0066CC);
  static const actionBlue = Color(0xFF0071E3);
  // Escuro (palco + vidro)
  static const night = Color(0xFF07090D); // fundo do palco
  static const nightRaised = Color(0xFF12161D); // dialogos, menus
  static const text = Color(0xFFF5F5F7); // texto principal
  static const text72 = Color(0xB8F5F5F7); // texto secundario
  static const text55 = Color(0x8CF5F5F7); // texto terciario
  static const glass = Color(0x0FFFFFFF); // vidro (branco 6%)
  static const glassHover = Color(0x1CFFFFFF); // vidro no hover (11%)
  static const glassEdge = Color(0x1AFFFFFF); // borda do vidro (10%)
  static const glassEdgeHover = Color(0x38FFFFFF); // borda no hover (22%)
  static const brightBlue = Color(0xFF2997FF); // links e foco no escuro
  static const live = Color(0xFF30D158); // online
  static const headlight = Color(0xFFFFAA5A); // brilho de farol
}

class TransluteTheme {
  static const String font = 'Inter';

  static TextStyle? _t(TextStyle? s, double tracking, {Color? color}) {
    if (s == null) return null;
    return s.copyWith(fontFamily: font, letterSpacing: tracking, color: color ?? s.color);
  }

  static TextTheme _text(TextTheme base, Color main, Color soft, Color link) {
    final b = base.apply(fontFamily: font, bodyColor: main, displayColor: main);
    return b.copyWith(
      titleLarge: _t(b.titleLarge, -0.3)?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: _t(b.titleMedium, -0.25),
      titleSmall: _t(b.titleSmall, -0.22),
      bodyLarge: _t(b.bodyLarge, -0.3),
      bodyMedium: _t(b.bodyMedium, -0.22),
      bodySmall: _t(b.bodySmall, -0.12, color: soft),
      labelLarge: _t(b.labelLarge, -0.12, color: link),
    );
  }

  static const _btnText = TextStyle(fontFamily: font, fontSize: 13, letterSpacing: -0.12);

  static ThemeData light(ThemeData base, List<ThemeExtension<dynamic>> extensions) {
    const pill = StadiumBorder();
    return base.copyWith(
      scaffoldBackgroundColor: TransluteColors.white,
      canvasColor: TransluteColors.white,
      cardColor: TransluteColors.mist,
      dialogBackgroundColor: TransluteColors.white,
      hoverColor: TransluteColors.mist,
      dividerColor: TransluteColors.hairline,
      hintColor: TransluteColors.steel,
      textTheme: _text(base.textTheme, TransluteColors.ink, TransluteColors.slate, TransluteColors.linkBlue),
      primaryTextTheme: _text(base.primaryTextTheme, TransluteColors.ink, TransluteColors.slate, TransluteColors.linkBlue),
      colorScheme: base.colorScheme.copyWith(
        primary: TransluteColors.actionBlue,
        secondary: TransluteColors.actionBlue,
        background: TransluteColors.mist,
        surface: TransluteColors.white,
        onSurface: TransluteColors.ink,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: TransluteColors.actionBlue,
          foregroundColor: TransluteColors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: pill,
          textStyle: _btnText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: TransluteColors.ink,
          side: const BorderSide(color: TransluteColors.steel, width: 1),
          shape: pill,
          textStyle: _btnText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: TransluteColors.linkBlue,
          splashFactory: NoSplash.splashFactory,
          shape: pill,
        ),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: TransluteColors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(980), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(980),
            borderSide: const BorderSide(color: TransluteColors.controlGray)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(980),
            borderSide: const BorderSide(color: TransluteColors.actionBlue)),
        hintStyle: const TextStyle(fontFamily: font, color: TransluteColors.steel, letterSpacing: -0.22),
      ),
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
      extensions: extensions,
    );
  }

  static ThemeData dark(ThemeData base, List<ThemeExtension<dynamic>> extensions) {
    const pill = StadiumBorder();
    return base.copyWith(
      scaffoldBackgroundColor: TransluteColors.night,
      canvasColor: TransluteColors.night,
      cardColor: TransluteColors.glass,
      dialogBackgroundColor: TransluteColors.nightRaised,
      hoverColor: TransluteColors.glass,
      dividerColor: TransluteColors.glassEdge,
      hintColor: TransluteColors.text55,
      textTheme: _text(base.textTheme, TransluteColors.text, TransluteColors.text72, TransluteColors.brightBlue),
      primaryTextTheme: _text(base.primaryTextTheme, TransluteColors.text, TransluteColors.text72, TransluteColors.brightBlue),
      colorScheme: base.colorScheme.copyWith(
        primary: TransluteColors.actionBlue,
        secondary: TransluteColors.brightBlue,
        background: TransluteColors.night,
        surface: TransluteColors.nightRaised,
        onSurface: TransluteColors.text,
      ),
      // Acao principal: pilula azul, sem sombra.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: TransluteColors.actionBlue,
          foregroundColor: TransluteColors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: pill,
          textStyle: _btnText,
        ),
      ),
      // Acao secundaria: pilula de vidro.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: TransluteColors.glass,
          foregroundColor: TransluteColors.text,
          side: const BorderSide(color: TransluteColors.glassEdge, width: 1),
          shape: pill,
          textStyle: _btnText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: TransluteColors.brightBlue,
          splashFactory: NoSplash.splashFactory,
          shape: pill,
        ),
      ),
      // Campos: pilula escura translucida; foco em azul.
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: const Color(0x40000000),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(980), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(980),
            borderSide: const BorderSide(color: TransluteColors.glassEdge)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(980),
            borderSide: const BorderSide(color: TransluteColors.brightBlue)),
        hintStyle: const TextStyle(fontFamily: font, color: TransluteColors.text55, letterSpacing: -0.22),
      ),
      dialogTheme: const DialogTheme(
        elevation: 0,
        backgroundColor: TransluteColors.nightRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
          side: BorderSide(color: TransluteColors.glassEdge, width: 1),
        ),
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: TransluteColors.nightRaised,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: TransluteColors.glassEdge, width: 1),
        ),
      ),
      tooltipTheme: base.tooltipTheme.copyWith(
        decoration: BoxDecoration(color: TransluteColors.text, borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontFamily: font, fontSize: 12, color: TransluteColors.ink),
      ),
      extensions: extensions,
    );
  }
}
