$ErrorActionPreference = 'Stop'
$arquivo = Join-Path $PSScriptRoot 'painel.html'
$bytes = [IO.File]::ReadAllBytes($arquivo)
$bom = $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
$utf8 = [Text.UTF8Encoding]::new($bom, $true)
$html = [IO.File]::ReadAllText($arquivo, $utf8)
if ($html.Contains('qi-menu-mobile-organizacao-v1')) {
    Write-Host 'Ajuste ja aplicado.'
    return
}
$quebra = if ($html.Contains("`r`n")) { "`r`n" } else { "`n" }
function Trocar-Bloco([string]$pagina, [string]$inicio, [string]$fim, [string]$novo) {
    $a = $pagina.IndexOf($inicio, [StringComparison]::Ordinal)
    $b = $pagina.IndexOf($fim, [StringComparison]::Ordinal)
    if ($a -lt 0 -or $b -le $a -or $a -ne $pagina.LastIndexOf($inicio, [StringComparison]::Ordinal) -or
        $b -ne $pagina.LastIndexOf($fim, [StringComparison]::Ordinal)) {
        throw "Trecho esperado ausente ou duplicado: $inicio. Nenhum arquivo foi alterado."
    }
    return $pagina.Substring(0,$a) + (($novo -split '\r?\n') -join $quebra) + $quebra + $pagina.Substring($b)
}
$menu = @'
    // qi-menu-mobile-organizacao-v1
    const mobile = document.createElement("button");
    mobile.type = "button";
    mobile.className = "qi-button qi-menu-mobile";
    mobile.textContent = "\u2630 Menu";
    mobile.setAttribute("aria-controls", barra.id);
    const fecharMobile = document.createElement("button");
    fecharMobile.type = "button";
    fecharMobile.className = "qi-button qi-menu-mobile";
    fecharMobile.textContent = "Fechar menu";
    const fundoMobile = document.createElement("div");
    fundoMobile.className = "qi-fundo-menu-mobile";
    fundoMobile.hidden = true;
    fundoMobile.setAttribute("aria-hidden", "true");
    marca?.before(mobile);
    barra.prepend(fecharMobile);
    barra.before(fundoMobile);
    const estiloMobile = document.createElement("style");
    estiloMobile.textContent = `
      .qi-menu-mobile,.qi-fundo-menu-mobile{display:none!important}
      @media screen and (max-width:767px){
        .qi-modern .qi-header .qi-menu-mobile:not([hidden]),#qi-barra-professor .qi-menu-mobile{display:inline-flex!important;min-height:44px}
        #qi-barra-professor:not([hidden]){position:fixed;inset:0 auto 0 0;z-index:1201;display:flex;flex-direction:column;gap:12px;width:min(320px,86vw);padding:14px;overflow-y:auto;background:var(--qi-panel,#14202b);border-inline-end:1px solid var(--qi-line)}
        .qi-fundo-menu-mobile:not([hidden]){display:block!important;position:fixed;inset:0;z-index:1200;background:#0009}
        #qi-barra-professor .qi-menus,#qi-barra-professor .qi-options{display:grid!important;gap:6px}
        #qi-barra-professor :is(button,summary){min-height:44px}
        #qi-barra-professor .qi-cabecalho-barra,#qi-barra-professor .qi-menu-fixar{display:none!important}
      }
    `;
    document.head.append(estiloMobile);
    const telaLarga = matchMedia("screen and (min-width: 768px)");
    let abertoMobile = false;
    const posicionarBarra = () => {
      const disponivel = marca && menu && !document.body.classList.contains("qi-demo-open");
      if (telaLarga.matches || !disponivel) abertoMobile = false;
      const fixa = Boolean(disponivel && telaLarga.matches);
      const drawer = Boolean(disponivel && !telaLarga.matches && abertoMobile);
      const compacta = fixa && pref.lateral === false;
      mobile.hidden = !disponivel || telaLarga.matches;
      mobile.setAttribute("aria-expanded", String(drawer));
      fundoMobile.hidden = !drawer;
      barra.classList.toggle("qi-barra-compacta", compacta);
      document.body.classList.toggle("qi-menu-compacto", compacta);
      document.body.classList.toggle("qi-menu-lateral", fixa);
      recolher.setAttribute("aria-expanded", String(!compacta));
      recolher.title = compacta ? "Expandir menu lateral" : "Recolher menu lateral";
      recolher.setAttribute("aria-label", recolher.title);
      fixar.setAttribute("aria-pressed", String(!compacta));
      fixar.title = compacta ? "Fixar barra expandida" : "Desafixar barra expandida";
      fixar.setAttribute("aria-label", fixar.title);
      fixar.querySelector("[data-pin-label]").textContent = compacta ? "Fixar barra" : "Barra fixada";
      home.setAttribute("aria-current", document.getElementById("qi-inicio")?.hidden === false ? "page" : "false");
      if (!marca || !menu) return;
      if (fixa && marca.parentElement !== cabecalhoBarra) cabecalhoBarra.prepend(marca);
      if (!fixa && marca.parentElement === cabecalhoBarra) marcaOrigem.after(marca);
      if ((fixa || drawer) && menu.parentElement !== barra) rodapeMenu.before(menu);
      if (!fixa && !drawer && menu.parentElement === barra) menuOrigem.after(menu);
      barra.hidden = !(fixa || drawer);
    };
    function fecharGaveta(voltarFoco) {
      if (!abertoMobile) return;
      abertoMobile = false;
      posicionarBarra();
      if (voltarFoco) mobile.focus();
    }
    mobile.onclick = () => { abertoMobile = true; posicionarBarra(); fecharMobile.focus(); };
    fecharMobile.onclick = fundoMobile.onclick = () => fecharGaveta(true);
    barra.addEventListener("click", evento => {
      if (abertoMobile && evento.target.closest("button[data-qi-page], .qi-menu-rodape button")) {
        setTimeout(() => fecharGaveta(false), 0);
      }
    });
    document.addEventListener("keydown", evento => {
      if (evento.key === "Escape" && abertoMobile && !document.querySelector("dialog[open]")) {
        evento.preventDefault();
        fecharGaveta(true);
      }
    });
'@
$html = Trocar-Bloco $html '    const telaLarga = matchMedia("screen and (min-width: 768px)");' '    telaLarga.addEventListener("change", posicionarBarra);' $menu

$organizador = @'
  let rascunhoOrdem = [];
  let ordemConfirmada = ordemBarras.map(([id]) => id);
  let versaoOrdem = 0;
  let envioOrdemPendente = false;
  const notaOrdem = organizador.querySelector("p");
  notaOrdem.textContent = "Use as setas para mover as faixas. A ordem pode ser sincronizada pela conta do professor.";
  organizador.querySelector("form").innerHTML =
    '<button type="button" class="qi-button primary" data-salvar>Salvar organiza&ccedil;&atilde;o</button> ' +
    '<button type="button" class="qi-button" data-padrao>Restaurar padr&atilde;o</button> ' +
    '<button type="submit" class="qi-button">Cancelar</button>';
  const statusOrdem = document.createElement("p");
  statusOrdem.setAttribute("role", "status");
  statusOrdem.hidden = true;
  acoesBarras.append(statusOrdem);

  function aplicarOrdemBarras() {
    for (const id of ordemConfirmada) topo.append(ordemBarras.find(item => item[0] === id)[2]);
  }
  function ordemValida(valor) {
    return Array.isArray(valor) && valor.length === 2 && valor.includes("clima") && valor.includes("provas");
  }
  function memorizarOrdem() {
    try { localStorage.setItem(chaveOrdemBarras, JSON.stringify(ordemConfirmada)); } catch (_) {}
  }
  function mostrarOrdemBarras() {
    itensBarras.replaceChildren();
    rascunhoOrdem.forEach((id, indice) => {
      const item = document.createElement("li");
      item.textContent = ordemBarras.find(barra => barra[0] === id)[1];
      for (const [passo, nome] of [[-1,"Subir"],[1,"Descer"]]) {
        const destino = indice + passo;
        const botao = document.createElement("button");
        botao.type = "button";
        botao.className = "qi-button";
        botao.textContent = passo < 0 ? "\u2191" : "\u2193";
        botao.dataset.barra = id;
        botao.setAttribute("aria-label", nome + " " + item.textContent);
        botao.disabled = destino < 0 || destino >= rascunhoOrdem.length;
        botao.onclick = () => {
          [rascunhoOrdem[indice], rascunhoOrdem[destino]] = [rascunhoOrdem[destino], rascunhoOrdem[indice]];
          mostrarOrdemBarras();
          itensBarras.querySelector('button[data-barra="' + id + '"]:not(:disabled)')?.focus();
        };
        item.append(botao);
      }
      itensBarras.append(item);
    });
  }
  aplicarOrdemBarras();
  window.quizPreferenciasRemotas?.ouvir(remoto => {
    if (!ordemValida(remoto?.ordemBarrasQuiz) || envioOrdemPendente) return;
    ordemConfirmada = [...remoto.ordemBarrasQuiz];
    memorizarOrdem();
    aplicarOrdemBarras();
  }, () => {});
  organizar.onclick = () => {
    rascunhoOrdem = [...ordemConfirmada];
    mostrarOrdemBarras();
    organizador.showModal();
  };
  organizador.querySelector("[data-padrao]").onclick = () => {
    rascunhoOrdem = ["clima","provas"];
    mostrarOrdemBarras();
  };
  organizador.querySelector("[data-salvar]").onclick = async () => {
    ordemConfirmada = [...rascunhoOrdem];
    memorizarOrdem();
    aplicarOrdemBarras();
    organizador.close();
    const versao = ++versaoOrdem;
    envioOrdemPendente = true;
    statusOrdem.hidden = false;
    statusOrdem.textContent = "Organiza\u00e7\u00e3o salva neste navegador.";
    try {
      if (window.quizPreferenciasRemotas) {
        await window.quizPreferenciasRemotas.salvar({ordemBarrasQuiz: ordemConfirmada});
        if (versao === versaoOrdem) statusOrdem.textContent = "Organiza\u00e7\u00e3o sincronizada.";
      }
    } catch (_) {
      if (versao === versaoOrdem) statusOrdem.textContent = "Organiza\u00e7\u00e3o salva neste navegador. A conta n\u00e3o confirmou a sincroniza\u00e7\u00e3o.";
    } finally {
      if (versao === versaoOrdem) envioOrdemPendente = false;
    }
  };
'@
$html = Trocar-Bloco $html '  function aplicarOrdemBarras() {' '  const coresFaixa = new Map(' $organizador
[IO.File]::WriteAllText($arquivo, $html, $utf8)
Write-Host 'Menu mobile e organizador atualizados no painel.html.' -ForegroundColor Green
