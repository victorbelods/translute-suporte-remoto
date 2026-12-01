"""
Aplica a marca "Translute Suporte Remoto" no codigo do RustDesk antes da compilacao.

Uso (na raiz do repositorio, com o submodulo libs/hbb_common ja baixado):
    python translute/branding.py          -> marca no codigo-fonte (antes do build)
    python translute/branding.py --msi    -> nomes de exibicao no instalador MSI
                                             (depois do res/msi/preprocess.py)

Cada troca confere se achou o trecho esperado. Se o RustDesk mudar o codigo e
a troca nao bater, o script para com erro, em vez de gerar um app pela metade.
"""
import re
import shutil
import sys
from pathlib import Path

# ---- Configuracao da marca -------------------------------------------------
NOME_INTERNO = "TransluteSuporteRemoto"   # processo, servico, pastas (sem espaco)
NOME_EXIBICAO = "Translute Suporte Remoto"  # o que o usuario ve
EMPRESA = "Translute"
ORG = "br.com.translute"
SITE = "https://www.grupolclog.com.br"     # link de suporte no Painel de Controle
SERVIDOR = "35.184.62.163"               # VM rustdesk-relay no GCP (gcloud-lc)
CHAVE = "9fFDffL41nzOUz3ZOargZJy2FWRh8IAmAGPh9ynQ2zU="
CONFIG_TRAVADA = {
    "approve-mode": "click",   # sem senha: so o numero + a pessoa clica em Aceitar
    # Servidor registrado como configurado: some o aviso "configure seu proprio
    # servidor" e ninguem troca o servidor pela tela de configuracoes.
    "custom-rendezvous-server": SERVIDOR,
    "key": CHAVE,
}
# -----------------------------------------------------------------------------

RAIZ = Path(__file__).resolve().parent.parent
ASSETS = RAIZ / "translute" / "assets"


def trocar(arquivo, antigo, novo, vezes=1, regex=False):
    p = RAIZ / arquivo
    texto = p.read_text(encoding="utf-8")
    achados = len(re.findall(antigo, texto)) if regex else texto.count(antigo)
    if achados != vezes:
        sys.exit(f"ERRO marca: {arquivo}: esperava {vezes}x '{antigo}', achei {achados}x")
    texto = re.sub(antigo, novo, texto) if regex else texto.replace(antigo, novo)
    p.write_text(texto, encoding="utf-8")
    print(f"ok  {arquivo}: {antigo[:60]!r}")


def copiar(origem, destino):
    shutil.copyfile(ASSETS / origem, RAIZ / destino)
    print(f"ok  {destino} <- {origem}")


def marca_codigo():
    cfg = "libs/hbb_common/src/config.rs"
    trocar(cfg, 'APP_NAME: RwLock<String> = RwLock::new("RustDesk".to_owned())',
           f'APP_NAME: RwLock<String> = RwLock::new("{NOME_INTERNO}".to_owned())')
    trocar(cfg, 'ORG: RwLock<String> = RwLock::new("com.carriez".to_owned())',
           f'ORG: RwLock<String> = RwLock::new("{ORG}".to_owned())')
    trocar(cfg, r'pub const RENDEZVOUS_SERVERS: &\[&str\] = &\[[^\]]*\];',
           f'pub const RENDEZVOUS_SERVERS: &[&str] = &["{SERVIDOR}"];', regex=True)
    trocar(cfg, r'pub const RS_PUB_KEY: &str = "[^"]*";',
           f'pub const RS_PUB_KEY: &str = "{CHAVE}";', regex=True)

    # Configuracoes travadas (OVERWRITE_SETTINGS vence o que o usuario salvar).
    # approve-mode=click: sem senha; o tecnico digita o numero e a pessoa clica em Aceitar.
    travadas = ", ".join(f'("{k}".to_owned(), "{v}".to_owned())' for k, v in CONFIG_TRAVADA.items())
    trocar(cfg, "pub static ref OVERWRITE_SETTINGS: RwLock<HashMap<String, String>> = Default::default();",
           f"pub static ref OVERWRITE_SETTINGS: RwLock<HashMap<String, String>> = RwLock::new(HashMap::from([{travadas}]));")

    # Traducoes: "RustDesk" vira o nome de exibicao (com espaco), nao o interno.
    trocar("src/lang.rs", "let app_name = crate::get_app_name();",
           f'let app_name = "{NOME_EXIBICAO}".to_owned();')

    # Titulo da janela: o lado nativo (main.cpp, via get_rustdesk_app_name) e o
    # lado Flutter (getWindowName) precisam bater, senao a instancia unica quebra.
    trocar("src/flutter.rs",
           "let name = crate::platform::wide_string(&crate::get_app_name());",
           f'let name = crate::platform::wide_string("{NOME_EXIBICAO}");')
    trocar("flutter/lib/common.dart",
           "String getWindowName({WindowType? overrideType}) {\n  final name = bind.mainGetAppNameSync();",
           f"String getWindowName({{WindowType? overrideType}}) {{\n  final name = '{NOME_EXIBICAO}';")

    # Dica da bandeja (icone perto do relogio).
    trocar("src/tray.rs", "                crate::get_app_name(),\n",
           f'                "{NOME_EXIBICAO}",\n', vezes=2)

    # Sem "Powered by RustDesk".
    trocar("flutter/lib/common.dart",
           'if (bind.mainGetBuildinOption(key: "hide-powered-by-me") == \'Y\') {',
           "if (true) {")

    # Propriedades do .exe (Gerenciador de Tarefas mostra a FileDescription).
    rc = "flutter/windows/runner/Runner.rc"
    trocar(rc, '"CompanyName", "Purslane Tech Pte. Ltd."', f'"CompanyName", "{EMPRESA}"')
    trocar(rc, '"FileDescription", "RustDesk Remote Desktop"', f'"FileDescription", "{NOME_EXIBICAO}"')
    trocar(rc, '"InternalName", "rustdesk"', f'"InternalName", "{NOME_INTERNO}"')
    trocar(rc, r'"LegalCopyright", "[^"]*"', f'"LegalCopyright", "Copyright (C) {EMPRESA}"', regex=True)
    trocar(rc, '"OriginalFilename", "rustdesk.exe"', f'"OriginalFilename", "{NOME_INTERNO}.exe"')
    trocar(rc, '"ProductName", "RustDesk"', f'"ProductName", "{NOME_EXIBICAO}"')

    # Links de suporte em "Programas e Recursos" (gravados pelo preprocess.py do MSI).
    trocar("res/msi/preprocess.py", '"https://github.com/rustdesk/rustdesk/issues/"', f'"{SITE}"')
    trocar("res/msi/preprocess.py", '"https://github.com/rustdesk/rustdesk"', f'"{SITE}"', vezes=2)

    design()

    # Icones e logos.
    copiar("icon.ico", "res/icon.ico")              # MSI e atalhos
    copiar("icon.ico", "res/tray-icon.ico")         # bandeja
    copiar("icon.ico", "flutter/windows/runner/resources/app_icon.ico")  # .exe
    copiar("icon_1024.png", "res/icon.png")
    copiar("icon_32.png", "res/32x32.png")
    copiar("icon_64.png", "res/64x64.png")
    copiar("icon_128.png", "res/128x128.png")
    copiar("icon_256.png", "res/128x128@2x.png")
    copiar("icon_256.png", "flutter/assets/icon.png")       # icone dentro do app
    copiar("logo_light.png", "flutter/assets/logo_light.png")  # topo, tema claro
    copiar("logo_dark.png", "flutter/assets/logo_dark.png")    # topo, tema escuro


def design():
    """Visual do DESIGN.md: branco/#f5f5f7, texto #1d1d1f, azul #0071e3 so nas acoes,
    pilulas, cantos 20-28px, sem sombra, fonte Inter, tema claro travado."""
    # Tema e fonte.
    copiar("../translute_theme.dart", "flutter/lib/translute_theme.dart")
    (RAIZ / "flutter/assets/fonts").mkdir(exist_ok=True)
    for f in ("Inter-Regular.ttf", "Inter-Medium.ttf", "Inter-SemiBold.ttf"):
        copiar(f"fonts/{f}", f"flutter/assets/fonts/{f}")
    trocar("flutter/pubspec.yaml", "\n  fonts:\n    - family: GestureIcons\n",
           "\n  fonts:\n"
           "    - family: Inter\n"
           "      fonts:\n"
           "        - asset: assets/fonts/Inter-Regular.ttf\n"
           "        - asset: assets/fonts/Inter-Medium.ttf\n"
           "          weight: 500\n"
           "        - asset: assets/fonts/Inter-SemiBold.ttf\n"
           "          weight: 600\n"
           "    - family: GestureIcons\n")

    c = "flutter/lib/common.dart"
    trocar(c, "import 'dart:async';\n", "import 'dart:async';\nimport 'translute_theme.dart';\n")
    # Cores-base usadas direto pelas telas.
    trocar(c, "static const Color grayBg = Color(0xFFEFEFF2);", "static const Color grayBg = Color(0xFFF5F5F7);")
    trocar(c, "static const Color accent = Color(0xFF0071FF);", "static const Color accent = Color(0xFF0071E3);")
    trocar(c, "static const Color accent50 = Color(0x770071FF);", "static const Color accent50 = Color(0x770071E3);")
    trocar(c, "static const Color accent80 = Color(0xAA0071FF);", "static const Color accent80 = Color(0xAA0071E3);")
    trocar(c, "static const Color border = Color(0xFFCCCCCC);", "static const Color border = Color(0xFFD6D6D6);")
    trocar(c, "static const Color idColor = Color(0xFF00B6F0);", "static const Color idColor = Color(0xFF1D1D1F);")
    trocar(c, "static const Color button = Color(0xFF2C8CFF);", "static const Color button = Color(0xFF0071E3);")
    # Tema claro do RustDesk vira a base; o tema Translute e aplicado por cima.
    trocar(c, "  static ThemeData lightTheme = ThemeData(", "  static ThemeData _rustdeskLightTheme = ThemeData(")
    trocar(c, "class MyTheme {\n  MyTheme._();\n",
           "class MyTheme {\n  MyTheme._();\n\n"
           "  static ThemeData lightTheme = TransluteTheme.light(_rustdeskLightTheme, <ThemeExtension<dynamic>>[\n"
           "    ColorThemeExtension.light.copyWith(\n"
           "      border: TransluteColors.hairline,\n"
           "      border2: TransluteColors.hairline,\n"
           "      highlight: TransluteColors.controlGray,\n"
           "      divider: TransluteColors.controlGray,\n"
           "    ),\n"
           "    TabbarTheme.light,\n"
           "  ]);\n")

    # Tela inicial no layout do AnyDesk: uma coluna so, sem painel lateral
    # (que tinha o campo de senha), "Este dispositivo" em destaque no topo.
    copiar("../translute_home.dart", "flutter/lib/translute_home.dart")
    trocar("flutter/lib/desktop/pages/desktop_home_page.dart",
           "        buildLeftPane(context),\n        if (!isIncomingOnly) const VerticalDivider(width: 1),\n",
           "        if (isIncomingOnly) buildLeftPane(context),\n")
    cp = "flutter/lib/desktop/pages/connection_page.dart"
    trocar(cp, "import 'package:flutter/material.dart';\n",
           "import 'package:flutter/material.dart';\n"
           "import 'package:flutter_hbb/translute_home.dart';\n"
           "import 'package:flutter_hbb/translute_theme.dart';\n")
    # Barra de endereco larga, cartao #f5f5f7 de 28px, sem borda.
    trocar(cp, "width: 320 + 20 * 2,", "width: double.infinity,")
    trocar(cp, "          borderRadius: const BorderRadius.all(Radius.circular(13)),\n"
               "          border: Border.all(color: Theme.of(context).colorScheme.background)),",
           "          color: TransluteColors.mist,\n"
           "          borderRadius: const BorderRadius.all(Radius.circular(28))),")
    trocar(cp, "constraints: const BoxConstraints(maxWidth: 600), child: w);",
           "constraints: const BoxConstraints(maxWidth: 960), child: w);")
    # "Este dispositivo" + numero grande entre a barra de endereco e as sessoes.
    trocar(cp, "            ).marginOnly(top: 22),\n            SizedBox(height: 12),\n",
           "            ).marginOnly(top: 22, right: 12),\n            TransluteHero(model: gFFI.serverModel),\n")

    # Sessao remota abre ajustada a janela (como o AnyDesk), nao em tamanho original.
    trocar("libs/hbb_common/src/config.rs",
           'keys::OPTION_VIEW_STYLE => self.get_string(key, "original", vec!["adaptive"]),',
           'keys::OPTION_VIEW_STYLE => self.get_string(key, "adaptive", vec!["original"]),')

    # Garantia extra do "so clique" na decisao da conexao (alem da config travada).
    trocar("libs/hbb_common/src/password_security.rs",
           'let mode = Config::get_option("approve-mode");',
           'let mode = "click".to_owned();')

    # Tema claro travado (a referencia e so clara).
    trocar("libs/hbb_common/src/config.rs",
           "pub static ref OVERWRITE_LOCAL_SETTINGS: RwLock<HashMap<String, String>> = Default::default();",
           'pub static ref OVERWRITE_LOCAL_SETTINGS: RwLock<HashMap<String, String>> = '
           'RwLock::new(HashMap::from([("theme".to_owned(), "light".to_owned())]));')


def marca_msi():
    # O preprocess.py usa o nome interno em tudo (pasta, servico, registro).
    # Aqui so troca o que e exibicao: nome no Painel de Controle e atalhos.
    trocar("res/msi/Package/Package.wxs", '<Package Name="$(var.Product)"',
           f'<Package Name="{NOME_EXIBICAO}"')
    for wxl in sorted((RAIZ / "res/msi/Package/Language").glob("*.wxl")):
        t = wxl.read_text(encoding="utf-8")
        wxl.write_text(t.replace(NOME_INTERNO, NOME_EXIBICAO), encoding="utf-8")
        print(f"ok  {wxl.relative_to(RAIZ)}")


if __name__ == "__main__":
    marca_msi() if "--msi" in sys.argv else marca_codigo()
    print("Marca Translute aplicada.")
