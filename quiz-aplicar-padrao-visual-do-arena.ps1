param([string]$Pasta = $PSScriptRoot)
$ErrorActionPreference = 'Stop'
$arquivoCss = Join-Path $Pasta 'quiz-interface.css'
$arquivoPainel = Join-Path $Pasta 'painel.html'
$utf8 = [Text.UTF8Encoding]::new($false, $true)
$css = [IO.File]::ReadAllText($arquivoCss,$utf8)
$painel = [IO.File]::ReadAllText($arquivoPainel,$utf8)
$marca = 'quiz-padrao-arena-tipografia-v1'
$referencia = [regex]'(?<=href=")quiz-interface\.css(?:\?[^"]*)?(?=")'
if ($referencia.Matches($painel).Count -ne 1 -or !$css.Contains('--qi-scale')) {
    throw 'Os arquivos do Quiz nao foram reconhecidos. Nenhum arquivo foi gravado.'
}
if ($css.Contains($marca) -and $painel.Contains($marca)) {
    Write-Host 'Padrao visual ja instalado.'
    return
}
$estilos = @'
/* quiz-padrao-arena-tipografia-v1 — medidas de style.css do Arena */
@media screen {
  html:root body.qi-modern {
    --qi-bg:#0b1118;
    --qi-panel:#14202b;
    --qi-input:#0e1923;
    --qi-line:#304252;
    --qi-text:#eef5fc;
    --qi-muted:#adbfce;
    --qi-button:#203240;
    --quiz-arena-title:"Barlow Condensed", Arial, sans-serif;
    --quiz-arena-body:Inter, Arial, sans-serif;
    --quiz-arena-base:calc(15px * var(--qi-scale,1));
    font-family:var(--quiz-arena-body)!important;
    font-size:var(--quiz-arena-base)!important;
    line-height:1.45!important;
    color-scheme:dark;
  }
  html[data-qi-theme="light"] body.qi-modern {
    --qi-bg:#f3f6fb;
    --qi-panel:#fff;
    --qi-input:#fff;
    --qi-line:#d6e0ea;
    --qi-muted:#52677a;
    --qi-text:#17334d;
    --qi-button:#e9f0f7;
    color-scheme:light;
  }
  html[data-qi-contrast="true"] body.qi-modern {
    --qi-bg:#000;
    --qi-panel:#000;
    --qi-input:#000;
    --qi-line:#fff;
    --qi-muted:#fff;
    --qi-text:#fff;
    --qi-button:#111;
    color-scheme:dark;
  }
  html[data-qi-theme="light"][data-qi-contrast="true"] body.qi-modern {
    --qi-bg:#fff;
    --qi-panel:#fff;
    --qi-input:#fff;
    --qi-line:#000;
    --qi-muted:#000;
    --qi-text:#000;
    --qi-button:#f1f1f1;
    color-scheme:light;
  }
  html:root:not([data-qi-palette="blue"],[data-qi-palette="violet"],[data-qi-palette="amber"]) {
    --qi-accent:#15c3ed;
    --qi-ink:#071920;
  }

  html:root body.qi-modern :is(h1,h2,h3) {
    font-family:var(--quiz-arena-title)!important;
    font-weight:700!important;
    letter-spacing:normal!important;
    line-height:1.15!important;
  }
  html:root body.qi-modern h1 {
    font-size:calc(clamp(1.65rem,4vw,2.7rem) * var(--qi-scale,1))!important;
  }
  html:root body.qi-modern h2 { font-size:calc(30px * var(--qi-scale,1))!important; }
  html:root body.qi-modern h3 { font-size:calc(22px * var(--qi-scale,1))!important; }
  html:root body.qi-modern .qi-heading h1 { margin:6px 0; overflow-wrap:anywhere; }
  html:root body.qi-modern p { line-height:1.6; }

  html:root body.qi-modern :is(button,.qi-button,.btn-acao,.btn-nav-icone).qi-button,
  html:root body.qi-modern :is(.qi-shell,.aba-conteudo,.qi-page,.qi-header,dialog,#qi-favoritos) :is(button,.btn-acao,.btn-dropdown-win) {
    font-family:var(--quiz-arena-body)!important;
    font-size:var(--quiz-arena-base)!important;
    font-weight:600!important;
    line-height:1.45!important;
    min-height:42px!important;
    border-radius:11px!important;
    transition:background .15s,border-color .15s,box-shadow .15s;
  }
  html:root body.qi-modern :is(button,.qi-button,.btn-acao):hover:not(:disabled) { border-color:var(--qi-accent); }
  html:root body.qi-modern :is(.qi-shell,.aba-conteudo,.qi-page,.qi-header,dialog) :is(button.primary,.qi-button.primary) {
    background:var(--qi-accent)!important;
    color:var(--qi-ink)!important;
    border-color:var(--qi-accent)!important;
  }
  html:root body.qi-modern :is(button,a,input,select,textarea,summary):focus-visible {
    outline:3px solid var(--qi-accent)!important;
    outline-offset:3px;
  }
  html:root body.qi-modern :is(input:not([type="checkbox"],[type="radio"],[type="range"],[type="color"],[type="hidden"]),select,textarea) {
    font-family:var(--quiz-arena-body)!important;
    font-size:var(--quiz-arena-base)!important;
    color:var(--qi-text)!important;
    background:var(--qi-input)!important;
    border:1px solid var(--qi-line)!important;
    border-radius:10px!important;
    min-height:44px;
  }
  html:root body.qi-modern :is(input[type="checkbox"],input[type="radio"],input[type="range"]) { accent-color:var(--qi-accent); }
  html:root body.qi-modern :is(.qi-card,.qi-search,#qi-favoritos) { border-radius:17px!important; }
  html:root body.qi-modern :is(.qi-header,.qi-shell,.qi-trail) svg.qi-nav-icon { inline-size:19px; block-size:19px; flex:none; }
  html:root body.qi-modern #qi-barra-professor .qi-menus summary,
  html:root body.qi-modern #qi-barra-professor .qi-menus summary b {
    font-family:var(--quiz-arena-body)!important;
    font-size:calc(13px * var(--qi-scale,1))!important;
    font-weight:600!important;
    line-height:1.25!important;
  }
  html:root body.qi-modern #qi-barra-professor .qi-menus summary { min-height:44px; padding:10px 9px; gap:10px; }
  html:root body.qi-modern #qi-barra-professor :is(button,.qi-button) {
    font-size:calc(12px * var(--qi-scale,1))!important;
    min-height:40px!important;
    border-radius:9px!important;
    line-height:1.3!important;
  }
  html:root body.qi-modern #qi-barra-professor .qi-menu-rodape button {
    min-height:34px!important;
    font-size:calc(11px * var(--qi-scale,1))!important;
  }
  html:root body.qi-modern #qi-barra-professor .qi-menu-recolher {
    width:28px; min-width:28px; min-height:32px!important; padding:3px!important; border-radius:50%!important;
  }
  html:root body.qi-modern #qi-barra-professor #qi-busca-lateral {
    font-size:calc(13px * var(--qi-scale,1))!important;
  }
  html:root body.qi-modern #qi-barra-professor .qi-limpar-menu { min-height:34px!important; }
  html:root body.qi-modern #qi-barra-professor :is(.qi-icone-menu>svg,.qi-nav-icon,.qi-button>svg) {
    inline-size:19px; block-size:19px; flex:none;
  }
  html:root body.qi-modern #qi-favoritos .qi-atalho-movel > button:not(:first-child) { font-size:calc(13px * var(--qi-scale,1))!important; }
}
@media screen and (max-width:767px) {
  html:root body.qi-modern :is(.qi-menus,.qi-header) :is(button,a.qi-button,summary) { min-height:44px!important; }
  html:root body.qi-modern .qi-shell .qi-heading { gap:12px; }
  html:root body.qi-modern dialog { max-inline-size:calc(100vw - 24px); }
}
'@
$cssNovo = $css
if (!$css.Contains($marca)) { $cssNovo = $css.TrimEnd() + "`r`n`r`n" + $estilos + "`r`n" }
$painelNovo = $referencia.Replace($painel,'quiz-interface.css?v=' + $marca)
$backup = Join-Path $Pasta ('backup-quiz-visual-' + (Get-Date -Format yyyyMMdd-HHmmss-fff))
[void][IO.Directory]::CreateDirectory($backup)
[IO.File]::Copy($arquivoCss,(Join-Path $backup 'quiz-interface.css'))
[IO.File]::Copy($arquivoPainel,(Join-Path $backup 'painel.html'))
try {
    [IO.File]::WriteAllText($arquivoCss,$cssNovo,$utf8)
    [IO.File]::WriteAllText($arquivoPainel,$painelNovo,$utf8)
} catch {
    [IO.File]::Copy((Join-Path $backup 'quiz-interface.css'),$arquivoCss,$true)
    [IO.File]::Copy((Join-Path $backup 'painel.html'),$arquivoPainel,$true)
    throw
}
Write-Host 'Padrao visual do Arena aplicado ao Quiz.' -ForegroundColor Green
