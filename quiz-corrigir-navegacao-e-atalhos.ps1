param([string]$Pasta = $PSScriptRoot)
$ErrorActionPreference = 'Stop'
$arquivoPainel = Join-Path $Pasta 'painel.html'
$arquivoInterface = Join-Path $Pasta 'quiz-interface.js'
$utf8 = [Text.UTF8Encoding]::new($false,$true)
$painel = [IO.File]::ReadAllText($arquivoPainel,$utf8)
$interface = [IO.File]::ReadAllText($arquivoInterface,$utf8)
if ($painel.Contains('quiz-navegacao-arena-v3')) { Write-Host 'Ajuste ja instalado.'; return }
function Atualizar-Trecho([string]$texto,[string]$antes,[string]$depois) {
    $nl = if ($texto.Contains("`r`n")) { "`r`n" } else { "`n" }
    $antes = ($antes -split '\r?\n') -join $nl
    $depois = ($depois -split '\r?\n') -join $nl
    if ([regex]::Matches($texto,[regex]::Escape($antes)).Count -ne 1) {
        throw ('Trecho diferente do esperado. Nenhum arquivo alterado. Trecho: ' + $antes.Substring(0,[Math]::Min(80,$antes.Length)))
    }
    return $texto.Replace($antes,$depois)
}
$antes = @'
['inicio','Visão geral'
'@
$depois = @'
['inicio','Início'
'@
$interface = Atualizar-Trecho $interface $antes $depois
$antes = @'
data-qi-page="inicio">Home</button>
'@
$depois = @'
data-qi-page="inicio">Início</button>
'@
$interface = Atualizar-Trecho $interface $antes $depois
$antes = @'
function setCurrent(id){page=id;const item=entries.find(x=>x[0]===id);if(!item)return;$('#qi-location').textContent=item[1];document.querySelectorAll('.qi-menus details').forEach(e=>{e.classList.toggle('qi-current',e.dataset.qiGroup===item[3]);e.open=false});document.querySelectorAll('[data-qi-page]').forEach(e=>e.setAttribute('aria-current',e.dataset.qiPage===id?'page':'false'));$('#qi-function-search').value='';$('#qi-search-results').replaceChildren()}
'@
$depois = @'
function setCurrent(id){
 page=id;
 const item=entries.find(entry=>entry[0]===id);
 const nome=item?.[1] || (id==='global' ? 'Visão global' : id);
 const grupo=gruposPainel.find(entry=>entry[0]===item?.[3]);
 const locationLabel=$('#qi-location');
 if(locationLabel)locationLabel.textContent=grupo ? grupo[1]+' › '+nome : nome;
 document.querySelectorAll('.qi-menus details').forEach(menu=>{
   const ativo=Boolean(grupo && menu.dataset.qiGroup===grupo[0]);
   menu.classList.toggle('qi-current',ativo);
   if(ativo)menu.open=true;
 });
 document.querySelectorAll('[data-qi-page]').forEach(botao=>botao.setAttribute('aria-current',botao.dataset.qiPage===id?'page':'false'));
 document.body.dataset.qiTela=id;
 const titulo=$('.qi-heading h1');
 if(titulo)titulo.textContent=nome;
 const busca=$('#qi-function-search');
 if(busca)busca.value='';
 $('#qi-search-results')?.replaceChildren();
 if(location.hash!=='#'+id)history.replaceState(history.state,'','#'+id);
}
'@
$interface = Atualizar-Trecho $interface $antes $depois
$antes = @'
function shell(){
'@
$depois = @'
const iconesPainel = {
 inicio:'<path d="m3 10 9-7 9 7v10a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1Z"/>',
 escolas:'<path d="M3 21h18M5 21V9l7-5 7 5v12M10 21v-5h4v5M9 11h1m4 0h1"/>',
 questoes:'<path d="M14 3H5v18h14V8Zm0 0v5h5M8 12h8m-8 4h6"/>',
 'banco-dados':'<circle cx="10.5" cy="10.5" r="6.5"/><path d="m16 16 5 5"/>',
 ativacao:'<rect x="4" y="4" width="16" height="17" rx="2"/><path d="m8 12 3 3 5-6"/>',
 monitoramento:'<path d="m9 8 7 4-7 4ZM5 5a10 10 0 0 0 0 14M19 5a10 10 0 0 1 0 14"/>',
 relatorios:'<rect x="4" y="3" width="16" height="18" rx="1"/><path d="M8 16v-3m4 3V8m4 8v-6"/>',
 suporte:'<circle cx="12" cy="12" r="9"/><path d="M9 9a3 3 0 1 1 4 3c-1 1-1 1-1 2m0 3h.01"/>',
 conta:'<circle cx="12" cy="8" r="4"/><path d="M4 21v-2a8 8 0 0 1 16 0v2"/>',
 identidade:'<circle cx="12" cy="12" r="4"/><path d="M12 2v3m0 14v3M2 12h3m14 0h3M5 5l2 2m10 10 2 2M5 19l2-2M17 7l2-2"/>'
};
const iconePainel=id=>'<svg class="qi-nav-icon" aria-hidden="true" focusable="false" width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">'+iconesPainel[id]+'</svg>';
function shell(){
'@
$interface = Atualizar-Trecho $interface $antes $depois
$antes = @'
<button type="button" data-qi-page="${x[0]}">${x[1]}</button>
'@
$depois = @'
<button type="button" data-qi-page="${x[0]}">${iconePainel(x[0])}<span>${x[1]}</span></button>
'@
$interface = Atualizar-Trecho $interface $antes $depois
$antes = @'
<div class="qi-trail"><button type="button" data-qi-page="inicio">Início</button> / <span id="qi-location">Cadastro de escolas</span></div>
'@
$depois = @'
<nav class="qi-trail" aria-label="Localização no painel"><button type="button" data-qi-page="inicio" aria-label="Início">${iconePainel("inicio")}</button><span>Você está em</span> <strong id="qi-location">Início</strong></nav>
'@
$interface = Atualizar-Trecho $interface $antes $depois
$antes = @'
${i}</span><h2>${t}</h2>
'@
$depois = @'
${iconePainel(id)}</span><h2>${t}</h2>
'@
$interface = Atualizar-Trecho $interface $antes $depois
$antes = @'
if(n)navigate(n.dataset.qiPage);
'@
$depois = @'
if(n){navigate(n.dataset.qiPage);if(panel)window.scrollTo(0,0);}
'@
$interface = Atualizar-Trecho $interface $antes $depois
$antes = @'
const quiz = Boolean(document.querySelector(".qi-shell"));
'@
$depois = @'
const quiz = true;
'@
$painel = Atualizar-Trecho $painel $antes $depois
$antes = @'
<h2>Meus atalhos</h2><div class="qi-actions" data-favoritos></div>
'@
$depois = @'
<details data-grade-atalhos><summary>Meus atalhos</summary><div class="qi-actions" data-favoritos></div></details>
'@
$painel = Atualizar-Trecho $painel $antes $depois
$antes = @'
favoritos.querySelector("details").open = true;
'@
$depois = @'
favoritos.querySelector("details:not([data-grade-atalhos])").open = true;
'@
$painel = Atualizar-Trecho $painel $antes $depois
$estilo = @'
<style id="quiz-navegacao-arena-v3">
@media screen {
  .qi-nav-icon { display:inline-block; flex:0 0 19px; vertical-align:middle; }
  body.qi-modern #qi-barra-professor :is(.qi-button,.qi-options button,.qi-menus summary,.qi-menus summary b) { font-weight:500!important; }
  #qi-barra-professor .qi-options button { display:flex; align-items:center; gap:9px; text-align:start; }
  #qi-barra-professor .qi-options button .qi-nav-icon, #qi-inicio .qi-shortcut .qi-nav-icon { color:var(--qi-accent); }
  #qi-inicio .qi-shortcut .qi-icon { display:inline-grid; place-items:center; width:28px; height:28px; }
  body.qi-modern .qi-shell .qi-trail { display:flex; align-items:center; gap:10px; flex-wrap:wrap; background:var(--qi-panel); border-inline-start:3px solid var(--qi-accent); padding:12px; border-radius:10px; margin-block:12px; }
  .qi-trail button { display:grid; place-items:center; min-width:38px; min-height:38px; background:#216b43; color:white; }
  #quiz-caminho-atual { display:none!important; }
  body[data-qi-tela]:not([data-qi-tela="inicio"]) .qi-shell :is(.qi-quick-links,#qi-favoritos,.qi-heading .qi-pill) { display:none!important; }
  #qi-favoritos [data-grade-atalhos]:not([open]) > [data-favoritos] { display:none!important; }
  #qi-favoritos > [data-grade-atalhos] > summary { font-weight:500!important; cursor:pointer; }
  #qi-favoritos [data-grade-atalhos][open] { margin-bottom:12px; }
  #qi-favoritos [data-favoritos] { margin-top:10px; }
  #qi-favoritos .qi-atalho-movel { display:grid; grid-template-columns:minmax(0,1fr) repeat(4,minmax(36px,auto)); }
  #qi-favoritos .qi-atalho-movel>button { min-width:0; padding-inline:5px; }
}
@media screen and (min-width:768px) {
  body.qi-modern.qi-menu-lateral #qi-barra-professor:not([hidden]) { position:fixed!important; inset:0 auto 0 0!important; height:100dvh; box-sizing:border-box; width:var(--qi-largura-menu,240px)!important; overflow-y:auto; }
  body.qi-modern.qi-menu-lateral #qi-barra-professor.qi-barra-compacta { width:72px!important; }
  body.qi-modern.qi-menu-lateral:not(.qi-demo-open) > :is(.qi-header,.qi-footer,.container:has(>.qi-shell)) { margin-inline:var(--qi-largura-menu,240px) 0!important; width:calc(100% - var(--qi-largura-menu,240px))!important; box-sizing:border-box; padding-inline:clamp(14px,2.2vw,34px)!important; }
}
</style>
'@
$posicao = $painel.LastIndexOf('</body>', [StringComparison]::OrdinalIgnoreCase)
if ($posicao -lt 0) { throw 'Fim do painel nao localizado. Nenhum arquivo alterado.' }
$painel = $painel.Insert($posicao,$estilo + "`r`n")
$painel = Atualizar-Trecho $painel 'src="quiz-interface.js"' 'src="quiz-interface.js?v=navegacao-arena-v3"'
$backup = Join-Path $Pasta ('backup-quiz-navegacao-' + (Get-Date -Format yyyyMMdd-HHmmss-fff))
[void][IO.Directory]::CreateDirectory($backup)
[IO.File]::Copy($arquivoPainel,(Join-Path $backup 'painel.html'))
[IO.File]::Copy($arquivoInterface,(Join-Path $backup 'quiz-interface.js'))
try {
    [IO.File]::WriteAllText($arquivoInterface,$interface,$utf8)
    [IO.File]::WriteAllText($arquivoPainel,$painel,$utf8)
} catch {
    [IO.File]::Copy((Join-Path $backup 'quiz-interface.js'),$arquivoInterface,$true)
    [IO.File]::Copy((Join-Path $backup 'painel.html'),$arquivoPainel,$true)
    throw
}
Write-Host 'Navegacao e atalhos do Quiz atualizados.' -ForegroundColor Green
