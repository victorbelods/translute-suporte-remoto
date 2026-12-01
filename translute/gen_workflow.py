"""Gera .github/workflows/translute-build.yml a partir do flutter-build.yml do RustDesk:
so ponte + Windows x64, com marca Translute e MSI. Rodar de novo quando atualizar o upstream."""
import sys, yaml
from pathlib import Path

REPO = Path(sys.argv[1])
src = (REPO / ".github/workflows/flutter-build.yml").read_text(encoding="utf-8")
# Mesmo comportamento do build "nightly" (upload-artifact = true), sem os inputs.
src = (src.replace("inputs.upload-artifact", "true")
          .replace("inputs.upload-tag", "'translute'")
          .replace("inputs.publish-update-metadata", "false"))
wf = yaml.safe_load(src)
env = wf["env"]
for k in ("ANDROID_SIGNING_KEY", "MACOS_P12_BASE64", "SIGN_BASE_URL"):
    env.pop(k, None)

bridge = wf["jobs"]["generate-bridge"]
bridge.pop("needs", None)

win = wf["jobs"]["build-for-windows-flutter"]
win["needs"] = ["generate-bridge"]
win["strategy"]["matrix"]["job"] = [j for j in win["strategy"]["matrix"]["job"] if j["arch"] == "x86_64"]

KEEP = [
    "Checkout source code",
    "Restore bridge files",
    "Install LLVM and Clang",
    "Install flutter",
    "Replace engine with rustdesk custom flutter engine",
    "Patch flutter",
    "Get Flutter packages (lockfile enforced)",
    "Install Rust toolchain",
    "Setup vcpkg with Github Actions binary cache",
    "Install vcpkg dependencies",
    "Build rustdesk",
    "Add MSBuild to PATH",
]
by_name = {s.get("name"): s for s in win["steps"]}
missing = [n for n in KEEP if n not in by_name]
if missing:
    sys.exit(f"Passos nao encontrados no upstream: {missing}")

# Downloads do GitHub as vezes falham na hora (ex.: "618 jwt:expired" no CDN).
# Nos passos PowerShell, troca Invoke-WebRequest por uma versao com novas tentativas.
RETRY_FN = (
    "function Get-Retry($Uri, $OutFile) { for ($i = 1; $i -le 6; $i++) { "
    "try { Invoke-WebRequest -Uri $Uri -OutFile $OutFile; return } "
    "catch { Write-Host \"download falhou (tentativa $i): $_\"; Start-Sleep -Seconds 20 } }; "
    "throw \"download falhou 6x: $Uri\" }\n"
)

steps = []
for n in KEEP:
    s = by_name[n]
    s.pop("if", None)  # so sobraram condicoes de arm64/cache, irrelevantes aqui
    if "Invoke-WebRequest -Uri" in s.get("run", "") and s.get("shell") in (None, "pwsh", "powershell"):
        s["run"] = RETRY_FN + s["run"].replace("Invoke-WebRequest -Uri", "Get-Retry -Uri")
    steps.append(s)
    if n == "Checkout source code":
        steps.append({
            "name": "Aplicar marca Translute",
            "shell": "bash",
            "run": "python3 translute/branding.py",
        })

steps.append({
    "name": "Montar MSI Translute",
    "run": "\n".join([
        "mkdir -Force ./SignOutput | Out-Null",
        "Move-Item ./rustdesk/rustdesk.exe ./rustdesk/TransluteSuporteRemoto.exe",
        "pushd ./res/msi",
        "python preprocess.py --arp -d ../../rustdesk --app-name TransluteSuporteRemoto --manufacturer Translute",
        "if ($LASTEXITCODE -ne 0) { throw 'preprocess.py falhou' }",
        "popd",
        "python translute/branding.py --msi",
        "if ($LASTEXITCODE -ne 0) { throw 'marca do MSI falhou' }",
        "pushd ./res/msi",
        "nuget restore msi.sln",
        "msbuild msi.sln -p:Configuration=Release -p:Platform=x64 /p:TargetVersion=Windows10",
        "if ($LASTEXITCODE -ne 0) { throw 'msbuild falhou' }",
        "$msi = Get-ChildItem ./Package/bin/*/Release/en-us/Package.msi | Select-Object -First 1",
        "popd",
        "Move-Item $msi.FullName ./SignOutput/TransluteSuporteRemoto-${{ env.VERSION }}-x64.msi",
        "Get-FileHash ./SignOutput/*.msi -Algorithm SHA256 | Format-List",
    ]),
})
steps.append({
    "name": "Guardar MSI (artifact)",
    "uses": "actions/upload-artifact@043fb46d1a93c77aae656e7c1c64a875d1fc6a0a",
    "with": {"name": "TransluteSuporteRemoto-msi", "path": "./SignOutput/*.msi", "if-no-files-found": "error"},
})
steps.append({
    "name": "Publicar release",
    "uses": "softprops/action-gh-release@de2c0eb89ae2a093876385947365aca7b0e5f844",
    "with": {"prerelease": True, "tag_name": "translute-${{ env.VERSION }}",
             "name": "Translute Suporte Remoto ${{ env.VERSION }}",
             "files": "./SignOutput/*.msi"},
})
win["steps"] = steps

out = {
    "name": "Translute Suporte Remoto - build Windows",
    "on": {"workflow_dispatch": None},
    "permissions": {"contents": "write"},
    "env": env,
    "jobs": {"generate-bridge": bridge, "build-windows": win},
}
text = yaml.safe_dump(out, sort_keys=False, allow_unicode=True, width=200)
text = text.replace("'on':", "on:")
header = ("# GERADO por gen_workflow.py a partir do flutter-build.yml do RustDesk.\n"
          "# So Windows x64 + marca Translute (translute/branding.py) + MSI.\n")
(REPO / ".github/workflows/translute-build.yml").write_text(header + text, encoding="utf-8")
print("ok", len(steps), "passos:", [s.get("name") for s in steps])
