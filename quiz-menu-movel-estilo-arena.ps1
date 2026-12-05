$ErrorActionPreference = 'Stop'
$arquivo = Join-Path $PSScriptRoot 'painel.html'
$utf8 = [Text.UTF8Encoding]::new($false,$true)
$html = [IO.File]::ReadAllText($arquivo,$utf8)
if ($html.Contains('quiz-menu-movel-arena-v1')) { Write-Host 'Menu movel ja instalado.'; return }
$nl = if ($html.Contains("`r`n")) { "`r`n" } else { "`n" }
function Trocar([string]$texto,[string]$antes,[string]$depois) {
    $antes = ($antes -split '\r?\n') -join $nl
    $depois = ($depois -split '\r?\n') -join $nl
    if ([regex]::Matches($texto,[regex]::Escape($antes)).Count -ne 1) { throw 'Trecho do Quiz diferente do esperado. Nenhum arquivo alterado.' }
    return $texto.Replace($antes,$depois)
}
$antes = @'
    const telaLarga = matchMedia("screen and (min-width: 768px)");
    const posicionarBarra = () => {
      const fixa = Boolean(marca && menu && telaLarga.matches && !document.body.classList.contains("qi-demo-open"));
      const compacta = pref.lateral === false;
      barra.classList.toggle("qi-barra-compacta", compacta);
      document.body.classList.toggle("qi-menu-compacto", fixa && compacta);
      recolher.setAttribute("aria-expanded", String(!compacta));
      recolher.title = compacta ? "Expandir menu lateral" : "Recolher menu lateral";
      recolher.setAttribute("aria-label", recolher.title);
      fixar.setAttribute("aria-pressed", String(!compacta));
      fixar.title = compacta ? "Fixar barra expandida" : "Desafixar barra expandida";
      fixar.setAttribute("aria-label", fixar.title);
      fixar.querySelector("[data-pin-label]").textContent = compacta ? "Fixar barra" : "Barra fixada";
      home.setAttribute("aria-current", document.getElementById("qi-inicio")?.hidden === false ? "page" : "false");
      if (fixa === !barra.hidden) return;
      const foco = document.activeElement;
      if (fixa) {
        cabecalhoBarra.prepend(marca);
        rodapeMenu.before(menu);
      } else {
        marcaOrigem.after(marca);
        menuOrigem.after(menu);
      }
      barra.hidden = !fixa;
      document.body.classList.toggle("qi-menu-lateral", fixa);
      if (foco && (marca.contains(foco) || menu.contains(foco))) foco.focus({preventScroll:true});
    };
'@
$depois = @'
    const telaLarga = matchMedia("screen and (min-width: 768px)");
    const abrirMenu = document.createElement("button");
    abrirMenu.type = "button";
    abrirMenu.id = "qi-menu-movel";
    abrirMenu.className = "qi-button";
    abrirMenu.setAttribute("aria-controls", barra.id);
    abrirMenu.innerHTML = icone('<path d="M4 6h16M4 12h16M4 18h16"/>') + "<span>Menu</span>";
    abrirMenu.hidden = true;
    document.querySelector(".qi-header")?.prepend(abrirMenu);
    const fundoMenu = document.createElement("div");
    fundoMenu.id = "qi-fundo-menu-movel";
    fundoMenu.hidden = true;
    barra.before(fundoMenu);
    let menuMovelAberto = false;
    const posicionarBarra = () => {
      const disponivel = Boolean(marca && menu && !document.body.classList.contains("qi-demo-open"));
      const desktop = disponivel && telaLarga.matches;
      const movel = disponivel && !telaLarga.matches;
      if (!movel) menuMovelAberto = false;
      const gaveta = movel && menuMovelAberto;
      const exibir = desktop || gaveta;
      const compacta = desktop && pref.lateral === false;
      abrirMenu.hidden = !movel;
      abrirMenu.setAttribute("aria-expanded", String(gaveta));
      fundoMenu.hidden = !gaveta;
      barra.classList.toggle("qi-gaveta-movel", gaveta);
      barra.classList.toggle("qi-barra-compacta", compacta);
      document.body.classList.toggle("qi-menu-lateral", desktop);
      document.body.classList.toggle("qi-menu-compacto", compacta);
      document.body.classList.toggle("qi-gaveta-movel-aberta", gaveta);
      recolher.setAttribute("aria-expanded", String(exibir && !compacta));
      recolher.title = gaveta ? "Fechar menu" : compacta ? "Expandir menu lateral" : "Recolher menu lateral";
      recolher.setAttribute("aria-label", recolher.title);
      fixar.setAttribute("aria-pressed", String(!compacta));
      fixar.title = compacta ? "Fixar barra expandida" : "Desafixar barra expandida";
      fixar.setAttribute("aria-label", fixar.title);
      fixar.querySelector("[data-pin-label]").textContent = compacta ? "Fixar barra" : "Barra fixada";
      home.setAttribute("aria-current", document.getElementById("qi-inicio")?.hidden === false ? "page" : "false");
      if (exibir === !barra.hidden) return;
      const foco = document.activeElement;
      if (exibir) {
        cabecalhoBarra.prepend(marca);
        rodapeMenu.before(menu);
      } else if (marca && menu) {
        marcaOrigem.after(marca);
        menuOrigem.after(menu);
      }
      barra.hidden = !exibir;
      if (foco && (marca?.contains(foco) || menu?.contains(foco))) foco.focus({preventScroll:true});
    };
    function fecharMenuMovel() {
      if (!menuMovelAberto) return;
      menuMovelAberto = false;
      posicionarBarra();
      if (!abrirMenu.hidden) abrirMenu.focus({preventScroll:true});
    }
    abrirMenu.onclick = () => {
      if (menuMovelAberto) return fecharMenuMovel();
      menuMovelAberto = true;
      posicionarBarra();
      recolher.focus({preventScroll:true});
    };
    fundoMenu.onclick = fecharMenuMovel;
    barra.addEventListener("click", evento => {
      if (menuMovelAberto && evento.target.closest("[data-qi-page],.qi-menu-rodape button")) {
        queueMicrotask(fecharMenuMovel);
      }
    });
    document.addEventListener("keydown", evento => {
      if (evento.key === "Escape" && menuMovelAberto && !document.querySelector("dialog[open]")) {
        evento.preventDefault();
        fecharMenuMovel();
      }
    });
'@
$html = Trocar $html $antes $depois
$antes = @'
    fixar.onclick = recolher.onclick = () => definirBarra(pref.lateral === false);
'@
$depois = @'
    fixar.onclick = () => definirBarra(pref.lateral === false);
    recolher.onclick = () => telaLarga.matches ? definirBarra(pref.lateral === false) : fecharMenuMovel();
'@
$html = Trocar $html $antes $depois
$css = @'
<style id="quiz-menu-movel-arena-v1">
#qi-menu-movel[hidden],#qi-fundo-menu-movel[hidden]{display:none!important}
@media screen and (max-width:767px){
 body.qi-modern:not(.qi-demo-open) > .qi-header {padding-top:64px!important}
 body.qi-modern #qi-menu-movel:not([hidden]){position:fixed;top:max(10px,env(safe-area-inset-top));left:max(12px,env(safe-area-inset-left));z-index:740;display:inline-flex;align-items:center;gap:8px;min-height:44px!important;background:var(--qi-panel);color:var(--qi-text);border:1px solid var(--qi-accent);border-radius:11px}
 #qi-fundo-menu-movel:not([hidden]){position:fixed;inset:0;background:#0008;z-index:750}
 body.qi-gaveta-movel-aberta{overflow-y:hidden!important}
 body.qi-modern #qi-barra-professor.qi-gaveta-movel:not([hidden]){position:fixed;inset:0 auto 0 0;z-index:751;width:min(280px,88vw);height:100dvh;box-sizing:border-box;display:flex;flex-direction:column;gap:10px;overflow:auto;overscroll-behavior:contain;padding:12px;background:var(--qi-panel);border-right:1px solid var(--qi-line)}
 #qi-barra-professor.qi-gaveta-movel .qi-cabecalho-barra{display:flex;align-items:center;justify-content:space-between;gap:8px}
 #qi-barra-professor.qi-gaveta-movel :is(.qi-menus,.qi-menu-rodape){display:grid;gap:5px;margin:0}
 #qi-barra-professor.qi-gaveta-movel :is(.qi-menus>details,.qi-options,button){min-width:0}
 #qi-barra-professor.qi-gaveta-movel :is(button,summary){min-height:44px!important}
 #qi-barra-professor.qi-gaveta-movel .qi-icone-menu{display:inline-flex!important}
 #qi-barra-professor.qi-gaveta-movel .qi-menu-fixar{display:none!important}
 #qi-barra-professor.qi-gaveta-movel .qi-controles-busca{position:relative}
 #qi-barra-professor.qi-gaveta-movel input{width:100%;min-width:0}
 #qi-barra-professor.qi-gaveta-movel .qi-options button[aria-current="page"]{border-color:var(--qi-accent)!important;background:color-mix(in srgb,var(--qi-accent) 16%,var(--qi-panel))!important}
}
</style>
'@
$pos = $html.LastIndexOf('</body>', [StringComparison]::OrdinalIgnoreCase)
if ($pos -lt 0) { throw 'Fim do painel nao localizado.' }
$backup = Join-Path $PSScriptRoot ('backup-quiz-menu-movel-' + (Get-Date -Format yyyyMMdd-HHmmss-fff))
[void][IO.Directory]::CreateDirectory($backup)
[IO.File]::Copy($arquivo,(Join-Path $backup 'painel.html'))
[IO.File]::WriteAllText($arquivo,$html.Insert($pos,$css + $nl),$utf8)
Write-Host 'Menu movel do Quiz instalado.' -ForegroundColor Green
