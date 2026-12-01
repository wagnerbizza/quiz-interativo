$ErrorActionPreference = 'Stop'
$caminho = Join-Path $PSScriptRoot 'painel.html'
$encoding = [Text.UTF8Encoding]::new($false, $true)
$original = [IO.File]::ReadAllText($caminho, $encoding)
if ($original.Contains('const estiloOrganizador =')) { Write-Host 'A janela ja esta ajustada.'; return }
$ancora = '  document.body.append(organizador);'
if ([regex]::Matches($original, [regex]::Escape($ancora)).Count -ne 1) {
    throw 'Organizador nao localizado. Nenhum arquivo foi alterado.'
}
$bloco = @'
  const estiloOrganizador = document.createElement("style");
  estiloOrganizador.textContent = `
#qi-organizador-barras{position:fixed;inset:0;margin:auto;width:min(34rem,calc(100% - 32px));max-width:none;max-height:calc(100dvh - 32px);overflow:auto;box-sizing:border-box;padding:20px;border:1px solid var(--qi-line,#344757);border-radius:16px;background:var(--qi-panel,#14202b);color:var(--qi-text,#edf5ff);box-shadow:0 16px 52px #0008}
#qi-organizador-barras::backdrop{background:#070d14b3}
#qi-organizador-barras h2{margin:0 0 8px}
#qi-organizador-barras p{margin:0 0 14px;color:var(--qi-muted,#aac0d0)}
#qi-organizador-barras ol{display:grid;gap:8px;margin:0 0 16px;padding:0;list-style:none}
#qi-organizador-barras li{display:flex;align-items:center;gap:6px;flex-wrap:wrap;padding:8px;border:1px solid var(--qi-line,#344757);border-radius:10px}
#qi-organizador-barras li button:first-of-type{margin-inline-start:auto}
#qi-organizador-barras form{display:flex;justify-content:flex-end}
  `;
  document.head.append(estiloOrganizador);
  document.body.append(organizador);
'@
$quebra = if ($original.Contains("`r`n")) { "`r`n" } else { "`n" }
$bloco = ($bloco -split '\r?\n') -join $quebra
$ajustado = $original.Replace($ancora, $bloco)
$ajustado = [regex]::Replace($ajustado, '(?m)(\["clima", ")[^"\r\n]+(", clima\])', '${1}Previs\u00e3o do tempo$2')
$ajustado = [regex]::Replace($ajustado, '(?m)(\["provas", ")[^"\r\n]+(", faixa\])', '${1}Avalia\u00e7\u00f5es ativas$2')
[IO.File]::WriteAllText($caminho, $ajustado, $encoding)
Write-Host 'Janela Organizar barras ajustada.' -ForegroundColor Green
