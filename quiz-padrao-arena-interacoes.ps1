$ErrorActionPreference = 'Stop'
$arquivo = Join-Path $PSScriptRoot 'painel.html'
$bytes = [IO.File]::ReadAllBytes($arquivo)
$bom = $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
$utf8 = [Text.UTF8Encoding]::new($bom, $true)
$html = [IO.File]::ReadAllText($arquivo,$utf8)
if ($html.Contains('qi-padrao-arena-interacoes')) { Write-Host 'Ajuste ja instalado.'; return }
if ($html.Contains('qi-padrao-arena-v2') -or $html.Contains('qi-padrao-arena-v1')) { throw 'Este arquivo foi preparado para o painel anterior aos ajustes visuais.' }
$head = [regex]::Matches($html,'(?im)^[ \t]*</head>[ \t]*\r?$')
if ($head.Count -ne 1 -or !$html.Contains('qi-barra-professor') -or !$html.Contains('qi-favoritos')) {
    throw 'Este painel difere da versao esperada. Nenhum arquivo foi alterado.'
}
$estilo = @'
<style id="qi-padrao-arena-interacoes">
@media screen {
  html:not([data-qi-theme="light"]):not([data-qi-contrast="true"]):not(.high-contrast) body.qi-modern {
    --qi-bg:#0b1118;
    --qi-panel:#14202b;
    --qi-input:#0e1923;
    --qi-line:#304252;
    --qi-text:#eef5fc;
    --qi-muted:#adbfce;
    --qi-button:#203240;
  }
  body.qi-modern {
    --qi-arena-radius:12px;
    --qi-arena-control:44px;
    --qi-arena-gap:10px;
  }
  body.qi-modern :is(.qi-shell,.aba-conteudo) .qi-card {
    border-radius:var(--qi-arena-radius);
    border-color:var(--qi-line);
  }
  body.qi-modern :is(.qi-shell,.aba-conteudo,.qi-header,#qi-favoritos,#qi-home-resumo) .qi-button {
    min-height:var(--qi-arena-control);
    border-radius:var(--qi-arena-radius);
  }
  body.qi-modern .qi-shell > .qi-heading h1 {
    font-weight:800;
    line-height:1.15;
  }
  body.qi-modern #qi-barra-professor {
    background:var(--qi-panel);
    color:var(--qi-text);
    scrollbar-color:var(--qi-muted) var(--qi-bg);
    scrollbar-width:thin;
  }
  body.qi-modern #qi-barra-professor .qi-brand small {
    line-height:1.3;
    letter-spacing:.06em;
  }
  body.qi-modern #qi-barra-professor [data-grupo-menu] {
    font-size:.72rem;
    letter-spacing:.11em;
    margin-inline:8px;
  }
  body.qi-modern #qi-barra-professor .qi-menus > details > summary {
    min-height:var(--qi-arena-control);
    padding:10px;
    gap:var(--qi-arena-gap);
    border-radius:var(--qi-arena-radius);
    line-height:1.25;
  }
  body.qi-modern #qi-barra-professor :is(.qi-button,summary):focus-visible,
  body.qi-modern #qi-favoritos :is(summary,input,button):focus-visible {
    outline:2px solid var(--qi-accent);
    outline-offset:2px;
  }
  body.qi-modern #qi-favoritos > details > summary {
    display:list-item;
    width:fit-content;
    max-width:100%;
    min-height:var(--qi-arena-control);
    margin-block:10px;
    padding:10px 14px;
    background:var(--qi-button);
    border:1px solid var(--qi-line);
    border-radius:var(--qi-arena-radius);
    color:var(--qi-text);
    font-weight:700;
    cursor:pointer;
  }
  body.qi-modern #qi-favoritos > details > fieldset {
    display:grid;
    grid-template-columns:repeat(auto-fit,minmax(min(100%,210px),1fr));
    gap:var(--qi-arena-gap);
    min-inline-size:0;
    margin:0;
    padding:12px;
    border:1px solid var(--qi-line);
    border-radius:var(--qi-arena-radius);
  }
  body.qi-modern #qi-favoritos fieldset > div {
    min-width:0;
    padding:10px;
    border:1px solid var(--qi-line);
    border-radius:10px;
    background:var(--qi-input);
    color:var(--qi-text);
    overflow-wrap:anywhere;
  }
  body.qi-modern #qi-favoritos fieldset label {
    display:inline-flex;
    align-items:center;
    min-height:36px;
    margin:4px 8px 0 0;
    gap:6px;
    cursor:pointer;
  }
  body.qi-modern #qi-favoritos fieldset input[type="checkbox"] {
    display:inline-block;
    flex:none;
    width:16px;
    height:16px;
    min-height:0!important;
    padding:0!important;
    margin:0!important;
    accent-color:var(--qi-accent);
  }
  body.qi-modern :is(.qi-shell,.aba-conteudo,.qi-header,#qi-favoritos,#qi-home-resumo,dialog) :is(.qi-button,button.btn-acao,button.btn-dropdown-win) {
    font-family:inherit!important;
    font-size:calc(.94rem * var(--qi-scale,1))!important;
    font-weight:700;
    line-height:1.25;
    min-height:var(--qi-arena-control);
    border-radius:var(--qi-arena-radius)!important;
  }
  body.qi-modern :is(.qi-shell,.aba-conteudo,.qi-header,#qi-favoritos,#qi-home-resumo,dialog) .qi-button:not(.primary,.qi-danger,[data-cor-atalho],[aria-current="page"],[data-ver-provas]) {
    background:var(--qi-button);
    border-color:var(--qi-line);
    color:var(--qi-text);
  }
  body.qi-modern :is(.qi-shell,.aba-conteudo,.qi-header,#qi-favoritos,#qi-home-resumo,dialog) :is(.qi-button,.btn-acao,.btn-dropdown-win):focus-visible {
    outline:2px solid var(--qi-accent);
    outline-offset:2px;
  }
  body.qi-modern #qi-barra-professor :is(.qi-button,.qi-menus summary) {
    font-family:inherit!important;
    font-size:calc(.94rem * var(--qi-scale,1))!important;
    font-weight:700;
    gap:10px;
  }
  body.qi-modern #qi-barra-professor :is(.qi-icone-menu, .qi-button > svg) {
    inline-size:19px;
    block-size:19px;
    flex:none;
  }
  body.qi-modern #qi-barra-professor .qi-menus > details > summary {
    border:1px solid transparent;
  }
  body.qi-modern #qi-barra-professor .qi-menus > details > summary:hover {
    background:var(--qi-button);
  }
  body.qi-modern #qi-barra-professor .qi-menus > details[open] > summary {
    background:color-mix(in srgb,var(--qi-accent) 10%,var(--qi-panel))!important;
    box-shadow:none!important;
  }
  body.qi-modern #qi-barra-professor .qi-menus > details > summary::after {
    color:var(--qi-text);
  }
  body.qi-modern #qi-barra-professor .qi-options .qi-button:not([aria-current="page"],[data-cor-atalho]) {
    background:transparent;
    border-color:transparent;
  }
  body.qi-modern #qi-barra-professor .qi-options .qi-button[aria-current="page"] {
    background:color-mix(in srgb,var(--qi-accent) 16%,var(--qi-panel))!important;
    color:var(--qi-text)!important;
    border-color:var(--qi-accent)!important;
    box-shadow:inset 3px 0 var(--qi-accent)!important;
  }
  body.qi-modern #qi-barra-professor .qi-options .qi-button:not([aria-current="page"]):hover {
    border-color:var(--qi-line);
  }
}
@media screen {
  #qi-favoritos .qi-atalho-movel {display:inline-flex;align-items:stretch;gap:4px;max-width:100%}
  #qi-favoritos .qi-atalho-movel > button:first-child {min-width:0;white-space:normal;overflow-wrap:anywhere}
  #qi-favoritos .qi-atalho-alca {min-inline-size:44px;min-block-size:44px;padding-inline:8px;touch-action:none;user-select:none;cursor:grab}
  #qi-favoritos .qi-atalho-arrastando {outline:2px solid var(--qi-accent);outline-offset:2px;border-radius:10px;cursor:grabbing}
  body.qi-modern dialog {max-inline-size:calc(100vw - 24px);max-block-size:calc(100dvh - 24px);overflow:auto}
}
</style>
'@
$nl = if ($html.Contains("`r`n")) { "`r`n" } else { "`n" }
$estilo = ($estilo -split '\r?\n') -join $nl

$antes = @'
        botoes.append(b);
'@
$depois = @'
        const item = document.createElement("span");
        item.className = "qi-atalho-movel";
        item.dataset.atalhoMovel = id;
        const alca = document.createElement("button");
        alca.type = "button";
        alca.className = "qi-button qi-atalho-alca";
        alca.dataset.atalhoAlca = id;
        alca.setAttribute("aria-label", "Ajustar ou mover " + nome);
        alca.setAttribute("aria-keyshortcuts", "ArrowLeft ArrowRight Shift+F10");
        alca.textContent = "\u283f";
        item.append(b,alca);
        botoes.append(item);
'@
$antes = ($antes -split '\r?\n') -join $nl
$depois = ($depois -split '\r?\n') -join $nl
if ([regex]::Matches($html,[regex]::Escape($antes)).Count -ne 1) { throw 'Trecho do painel diferente do esperado. Nenhum arquivo foi alterado.' }
$html = $html.Replace($antes,$depois)

$antes = @'
    function opcoesDaAba(id) {
'@
$depois = @'
    function moverAtalho(id, destino) {
      if (id === destino) return false;
      const grupo = favoritas.has(id) ? favoritas : atalhos;
      if (!favoritas.has(id) && favoritas.has(destino)) return false;
      const ordem = [...grupo];
      const de = ordem.indexOf(id), para = ordem.indexOf(destino);
      if (de < 0 || para < 0) return false;
      ordem.splice(de,1);
      ordem.splice(para,0,id);
      grupo.clear();
      ordem.forEach(item=>grupo.add(item));
      atualizarPreferencias();
      [...favoritos.querySelectorAll("[data-atalho-alca]")].find(item=>item.dataset.atalhoAlca===id)?.focus({preventScroll:true});
      return true;
    }
    let arraste, toque, tempoToque, cliqueBloqueadoAte=0;
    favoritos.addEventListener("pointerdown",evento=>{
      const alca=evento.target.closest("[data-atalho-alca]");
      if(!alca||!evento.isPrimary||evento.button!==0)return;
      arraste={id:evento.pointerId,alca,x:evento.clientX,y:evento.clientY,movido:false};
      alca.setPointerCapture(evento.pointerId);
    });
    favoritos.addEventListener("pointermove",evento=>{
      if(arraste?.id!==evento.pointerId)return;
      if(Math.hypot(evento.clientX-arraste.x,evento.clientY-arraste.y)>8)arraste.movido=true;
      arraste.alca.closest("[data-atalho-movel]").classList.toggle("qi-atalho-arrastando",arraste.movido);
    });
    function terminarArraste(evento) {
      if(arraste?.id!==evento.pointerId)return;
      const {alca,movido}=arraste;
      arraste=undefined;
      alca.closest("[data-atalho-movel]").classList.remove("qi-atalho-arrastando");
      if(evento.type!=="pointerup"||!movido)return;
      cliqueBloqueadoAte=Date.now()+500;
      const alvo=document.elementFromPoint(evento.clientX,evento.clientY)?.closest("[data-atalho-movel]");
      if(alvo&&favoritos.contains(alvo))moverAtalho(alca.dataset.atalhoAlca,alvo.dataset.atalhoMovel);
    }
    for(const nome of ["pointerup","pointercancel","lostpointercapture"])favoritos.addEventListener(nome,terminarArraste);
    favoritos.addEventListener("click",evento=>{
      const alca=evento.target.closest("[data-atalho-alca]");
      if(!alca)return;
      if(Date.now()<cliqueBloqueadoAte){evento.preventDefault();evento.stopImmediatePropagation();return;}
      if(!dialogo.open)opcoesDaAba(alca.dataset.atalhoAlca);
    },true);
    document.addEventListener("keydown",evento=>{
      const alca=evento.target.closest("[data-atalho-alca]");
      const pagina=evento.target.closest("[data-qi-page]");
      const id=alca?.dataset.atalhoAlca||pagina?.dataset.qiPage;
      if(!id||!paginas.has(id)||dialogo.open)return;
      if(evento.key==="ContextMenu"||(evento.shiftKey&&evento.key==="F10")){
        evento.preventDefault();
        opcoesDaAba(id);
      }else if(alca&&["ArrowLeft","ArrowRight"].includes(evento.key)){
        evento.preventDefault();
        const grupo=favoritas.has(id)?[...favoritas]:[...atalhos].filter(item=>!favoritas.has(item));
        moverAtalho(id,grupo[grupo.indexOf(id)+(evento.key==="ArrowLeft"?-1:1)]);
      }
    });
    const cancelarToque=()=>{clearTimeout(tempoToque);toque=undefined;};
    document.addEventListener("pointerdown",evento=>{
      if(evento.pointerType!=="touch"||!evento.isPrimary)return;
      const botao=evento.target.closest("#qi-favoritos [data-qi-page],#qi-barra-professor [data-qi-page],.qi-quick-links [data-qi-page]");
      if(!botao||!paginas.has(botao.dataset.qiPage))return;
      cancelarToque();
      toque={id:evento.pointerId,x:evento.clientX,y:evento.clientY};
      tempoToque=setTimeout(()=>{
        if(dialogo.open||!botao.isConnected)return;
        cliqueBloqueadoAte=Date.now()+700;
        opcoesDaAba(botao.dataset.qiPage);
      },600);
    },true);
    document.addEventListener("pointermove",evento=>{
      if(toque?.id===evento.pointerId&&Math.hypot(evento.clientX-toque.x,evento.clientY-toque.y)>10)cancelarToque();
    },true);
    for(const nome of ["pointerup","pointercancel"])document.addEventListener(nome,cancelarToque,true);
    document.addEventListener("click",evento=>{
      if(Date.now()<cliqueBloqueadoAte&&evento.target.closest("#qi-favoritos [data-qi-page],#qi-barra-professor [data-qi-page],.qi-quick-links [data-qi-page]")){
        evento.preventDefault();evento.stopImmediatePropagation();
      }
    },true);
    function opcoesDaAba(id) {
'@
$antes = ($antes -split '\r?\n') -join $nl
$depois = ($depois -split '\r?\n') -join $nl
if ([regex]::Matches($html,[regex]::Escape($antes)).Count -ne 1) { throw 'Trecho do painel diferente do esperado. Nenhum arquivo foi alterado.' }
$html = $html.Replace($antes,$depois)

$antes = @'
As escolhas de atalhos, favoritos e cores ficam neste navegador.
'@
$depois = @'
Atalhos, favoritos e cores são salvos neste aparelho e sincronizados quando a conta confirma a gravação.
'@
$antes = ($antes -split '\r?\n') -join $nl
$depois = ($depois -split '\r?\n') -join $nl
if ([regex]::Matches($html,[regex]::Escape($antes)).Count -ne 1) { throw 'Trecho do painel diferente do esperado. Nenhum arquivo foi alterado.' }
$html = $html.Replace($antes,$depois)

$antes = @'
Atalhos, favoritos e cores são sincronizados pela conta do professor. Clique com o botão direito em um atalho ou use Escolher atalhos e favoritos.
'@
$depois = @'
Arraste pela alça para mudar a ordem. Abra os ajustes pelo botão direito, toque longo ou Shift+F10. Favoritos aparecem primeiro.
'@
$antes = ($antes -split '\r?\n') -join $nl
$depois = ($depois -split '\r?\n') -join $nl
if ([regex]::Matches($html,[regex]::Escape($antes)).Count -ne 1) { throw 'Trecho do painel diferente do esperado. Nenhum arquivo foi alterado.' }
$html = $html.Replace($antes,$depois)

$antes = @'
      const destino = e.target.closest("[data-qi-page]");
      if (!destino || !paginas.has(destino.dataset.qiPage) || dialogo.open) return;
      e.preventDefault();
      opcoesDaAba(destino.dataset.qiPage);
'@
$depois = @'
      const destino = e.target.closest("[data-qi-page],[data-atalho-alca]");
      const id = destino?.dataset.atalhoAlca || destino?.dataset.qiPage;
      if (!id || !paginas.has(id)) return;
      e.preventDefault();
      cancelarToque();
      if (!dialogo.open) opcoesDaAba(id);
'@
$antes = ($antes -split '\r?\n') -join $nl
$depois = ($depois -split '\r?\n') -join $nl
if ([regex]::Matches($html,[regex]::Escape($antes)).Count -ne 1) { throw 'Trecho do painel diferente do esperado. Nenhum arquivo foi alterado.' }
$html = $html.Replace($antes,$depois)

# Insere apos os estilos da pagina para manter a prioridade das regras.
$posicao = $html.LastIndexOf('</body>', [StringComparison]::OrdinalIgnoreCase)
if ($posicao -lt 0) { throw 'Fim do painel nao localizado. Nenhum arquivo foi alterado.' }
[IO.File]::WriteAllText($arquivo,$html.Insert($posicao,$estilo+$nl),$utf8)
Write-Host 'Aparencia do painel e atalhos atualizada.' -ForegroundColor Green
