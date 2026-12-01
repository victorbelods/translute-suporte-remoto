# Translute Suporte Remoto

Acesso remoto próprio da Translute. É o RustDesk (open source, AGPL-3.0) compilado
com a nossa marca, falando só com o nosso servidor no GCP.

## Como funciona

| Peça | Onde |
|---|---|
| Servidor (ID + relay) | VM `rustdesk-relay` no GCP (`gcloud-lc`), IP `35.184.62.163`, portas 21115-21119 |
| Marca (nome, ícone, servidor, chave) | `translute/branding.py` + `translute/assets/` |
| Build | GitHub Actions → workflow **Translute Suporte Remoto - build Windows** |
| Saída | MSI em *Releases* (`translute-<versão>`), pronto pra GPO |

O código do RustDesk fica **intocado** no repositório. A marca é aplicada só na hora
do build, pelo `branding.py`. Assim, atualizar pra uma versão nova do RustDesk é só
sincronizar o fork.

- Nome interno (processo, serviço, pasta): `TransluteSuporteRemoto`. Não pode ter espaço,
  porque o RustDesk cria o serviço com `sc create <nome>` sem aspas.
- Nome de exibição (janela, bandeja, Painel de Controle, atalhos): **Translute Suporte Remoto**.

## Gerar uma versão nova

ONDE: no navegador, em github.com/victorbelods/translute-suporte-remoto

1. Aba **Actions** → **Translute Suporte Remoto - build Windows** → **Run workflow**.
2. Espera uns 60 a 90 minutos.
3. O MSI aparece em **Releases**.

Ou, no terminal (ONDE: qualquer PowerShell com o `gh` logado):

```powershell
gh workflow run translute-build.yml -R victorbelods/translute-suporte-remoto
```

## Atualizar pra versão nova do RustDesk

ONDE: PowerShell, na pasta `C:\TI\src\translute-suporte-remoto`

```powershell
gh repo sync victorbelods/translute-suporte-remoto
git pull
python translute/gen_workflow.py .   # regenera o workflow a partir do upstream
git add .github/workflows/translute-build.yml; git commit -m "Regenera workflow"; git push
```

Se o RustDesk mudar algum trecho que o `branding.py` troca, o build **falha** com
`ERRO marca: <arquivo>: esperava ...`. Nesse caso, é só ajustar o trecho no
`branding.py`. Nunca sai um app com metade da marca.

## Trocar servidor, chave ou ícone

- Servidor e chave: as constantes `SERVIDOR` e `CHAVE` no topo do `branding.py`.
  A chave pública aparece no log de boot da VM, na linha `RUSTDESK_PUBKEY=`.
- Ícone e logos: os arquivos em `translute/assets/`. O ícone é `icon.ico` mais os PNGs
  `icon_32`, `64`, `128`, `256` e `1024`. Os logos do topo do app têm no máximo 300×60
  na tela, e ficam em `logo_light.png` (tema claro) e `logo_dark.png` (tema escuro).

## Visual

Protótipo aprovado em 01/12/2026: https://claude.ai/artifact/AuV5QxfmQ1A1WkLFhGNJke
Mistura o layout do AnyDesk, o acabamento da Apple (DESIGN.md), cartões de vidro e a
fluidez da referência TTM. Aplicado por `translute/translute_theme.dart` (tema escuro
travado) e `translute/translute_home.dart`:

- palco escuro `#07090d` com brilho de faróis (`TransluteStage`);
- barra de endereço em pílula de vidro numa linha só: logo, campo, Conectar, mais;
- "Este dispositivo" com o número em 72px branco, Copiar e instrução (`TransluteHero`);
- sessões em cartões de vidro translúcido, borda fina que acende no hover;
- fonte Inter (OFL, em `assets/fonts/`); azul `#0071e3` só nas ações;
- sessão remota abre ajustada à janela (como o AnyDesk).

## Acesso

- PC **sem** senha definida: o técnico digita o número e a pessoa clica em **Aceitar**.
- PC **com** senha permanente definida pelo TI: entra direto com a senha, sem aceite
  (acesso não supervisionado, como o AnyDesk).
- Senha temporária na tela fica desligada (`verification-method=use-permanent-password`).
Travado em `CONFIG_TRAVADA` no `branding.py`.
