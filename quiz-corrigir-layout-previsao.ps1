$ErrorActionPreference = 'Stop'
$caminho = Join-Path $PSScriptRoot 'quiz-previsao.js'
$bytes = [IO.File]::ReadAllBytes($caminho)
$bom = $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
$encoding = [Text.UTF8Encoding]::new($bom, $true)
$original = [IO.File]::ReadAllText($caminho, $encoding)
$marcador = '#arenaWeather .arena-weather-days article { display:grid;'
if ($original.Contains($marcador)) {
    Write-Host 'O layout da previsao ja foi ajustado.'
    return
}
$ancora = ' document.head.append(styles);'
if ([regex]::Matches($original, [regex]::Escape($ancora)).Count -ne 1) {
    throw 'Versao diferente da esperada. Nenhum arquivo foi alterado.'
}
$bloco = @'
 styles.textContent += `
#arenaWeather > summary { display:flex; align-items:center; flex-wrap:wrap; gap:8px 14px; box-sizing:border-box; padding:12px 52px 12px 16px; cursor:pointer; }
#qi-home-clima .arena-weather-card #arenaWeather > summary { display:flex; flex-direction:column; align-items:flex-start; justify-content:center; gap:6px; }
#arenaWeather .arena-weather-condition { display:flex; flex-wrap:wrap; gap:6px 12px; color:var(--qi-muted,#a9c2d5); }
#arenaWeather .arena-weather-body { display:grid; gap:12px; padding:14px 16px 16px; border-top:1px solid var(--line); overflow:auto; color:var(--qi-muted,#b5c9d9); }
#arenaWeather .arena-weather-body p { margin:0; line-height:1.45; }
#arenaWeather .arena-weather-days { display:grid; grid-template-columns:repeat(auto-fit,minmax(min(135px,100%),1fr)); gap:8px; }
#arenaWeather .arena-weather-days article { display:grid; align-content:start; gap:5px; padding:10px; border:1px solid var(--line); border-radius:8px; background:var(--qi-panel,#14202b); }
#arenaWeather .arena-weather-days strong { color:var(--qi-text,#edf5ff); }
#arenaWeather form { display:flex; align-items:end; flex-wrap:wrap; gap:8px; margin:0; }
#arenaWeather form label { display:grid; flex:1 1 160px; min-width:0; gap:4px; }
#arenaWeather :is(input:not([type=range]),select,button) { box-sizing:border-box; max-width:100%; padding:8px 10px; border:1px solid var(--line); border-radius:8px; background:var(--qi-panel,#20313e); color:var(--qi-text,#edf5ff); font:inherit; }
#arenaWeather button { cursor:pointer; }
#arenaWeather button:disabled { opacity:.65; cursor:wait; }
#arenaWeather .arena-weather-results { display:flex; flex-wrap:wrap; gap:6px; }
#arenaWeather a { color:var(--accent); }
`;
'@
$quebra = if ($original.Contains("`r`n")) { "`r`n" } else { "`n" }
$bloco = ($bloco -split '\r?\n') -join $quebra
[IO.File]::WriteAllText($caminho, $original.Replace($ancora, $bloco + $quebra + $ancora), $encoding)
Write-Host 'Layout da previsao ajustado.' -ForegroundColor Green
