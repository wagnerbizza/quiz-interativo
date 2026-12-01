$ErrorActionPreference = 'Stop'
$caminho = Join-Path $PSScriptRoot 'painel.html'
$bytes = [IO.File]::ReadAllBytes($caminho)
$bom = $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
$encoding = [Text.UTF8Encoding]::new($bom, $true)
$original = [IO.File]::ReadAllText($caminho, $encoding)
if ($original.Contains('id="qi-layout-arena"')) { Write-Host 'Layout ja ajustado.'; return }
$ancora = '  topo.before(acoesBarras);'
foreach ($trecho in @($ancora, '</body>')) {
    if ([regex]::Matches($original, [regex]::Escape($trecho)).Count -ne 1) {
        throw 'Versao diferente da esperada. Nenhum arquivo foi alterado.'
    }
}
$estilo = @'
<style id="qi-layout-arena">
body.qi-modern .container:has(> .qi-shell){width:100%!important;max-width:none!important;box-sizing:border-box;padding-inline:clamp(16px,2vw,34px)!important}
@media(min-width:1100px){
 body.qi-modern.qi-menu-lateral:not(.qi-demo-open) #qi-barra-professor:not(.qi-barra-compacta){width:clamp(254px,17vw,324px)}
 body.qi-modern.qi-menu-lateral:not(.qi-demo-open) .container:has(> .qi-shell){padding-inline-start:calc(clamp(254px,17vw,324px) + 34px)!important}
 body.qi-modern.qi-menu-lateral.qi-menu-compacto:not(.qi-demo-open) .container:has(> .qi-shell){padding-inline-start:104px!important}
}
body.qi-modern .qi-shell > .qi-heading{background:var(--qi-panel,#14202b);border-inline-start:4px solid var(--qi-accent,#16c9f3);border-radius:12px;padding:18px 20px;gap:12px;flex-wrap:wrap}
body.qi-modern .qi-heading .qi-acoes-barras{margin-inline-start:auto}
body.qi-modern .qi-shell > .qi-search{background:color-mix(in srgb,var(--qi-accent,#16c9f3) 10%,var(--qi-panel,#14202b));border:1px solid var(--qi-accent,#16c9f3);border-radius:14px}
body.qi-modern #qi-informacoes-topo #qi-home-clima .arena-weather-card #arenaWeather > summary{display:flex;flex-direction:row;justify-content:flex-start;align-items:center;text-align:start;gap:8px 14px;padding:12px 52px 12px 18px}
body.qi-modern #qi-home-clima #arenaWeather .arena-weather-condition{justify-content:flex-start;text-align:start}
@media(max-width:700px){
 body.qi-modern #qi-informacoes-topo #qi-home-clima .arena-weather-card #arenaWeather > summary{flex-direction:column;align-items:flex-start;gap:4px}
 body.qi-modern .qi-heading .qi-acoes-barras{margin-inline-start:0}
}
</style>
'@
$posicao = @'
  acoesBarras.classList.add("qi-acoes-barras");
  const cabecalhoPainel = atalhos.closest(".qi-shell").querySelector(".qi-heading");
  if (cabecalhoPainel) cabecalhoPainel.append(acoesBarras);
  else topo.before(acoesBarras);
  const buscaPainel = atalhos.closest(".qi-shell").querySelector(".qi-search");
  const resultadosBusca = document.getElementById("qi-search-results");
  if (buscaPainel && resultadosBusca) atalhos.before(buscaPainel, resultadosBusca);
'@
$quebra = if ($original.Contains("`r`n")) { "`r`n" } else { "`n" }
$estilo = ($estilo -split '\r?\n') -join $quebra
$posicao = ($posicao -split '\r?\n') -join $quebra
$ajustado = $original.Replace($ancora, $posicao).Replace('</body>', $estilo + $quebra + '</body>')
[IO.File]::WriteAllText($caminho, $ajustado, $encoding)
Write-Host 'Layout do painel e faixa de previsao ajustados.' -ForegroundColor Green
