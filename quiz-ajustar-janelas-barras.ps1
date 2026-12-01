$ErrorActionPreference = 'Stop'
$arquivo = Join-Path $PSScriptRoot 'painel.html'
$bytes = [IO.File]::ReadAllBytes($arquivo)
$bom = $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
$utf8 = [Text.UTF8Encoding]::new($bom, $true)
$html = [IO.File]::ReadAllText($arquivo, $utf8)

if ($html.Contains('qi-janelas-barras-arrastaveis')) {
    Write-Host 'Ajuste ja aplicado.'
    return
}

$inicio = [regex]::Matches($html, '(?m)^[ \t]*function abrirAjustesBarra\s*\(\s*eClima\s*\)\s*\{')
$fim = [regex]::Matches($html, '(?m)^[ \t]*function abrirProvasAtivas\s*\(\s*\)\s*\{')
if ($inicio.Count -ne 1 -or $fim.Count -ne 1 -or $fim[0].Index -le $inicio[0].Index) {
    throw 'O bloco de configuracao difere da versao enviada. Nenhum arquivo foi alterado.'
}
$a = $inicio[0].Index
$b = $fim[0].Index
$anterior = $html.Substring($a, $b - $a)
if (-not $anterior.Contains('ajustesBarra.showModal()') -or
    -not $anterior.Contains('[[clima, true], [faixa, false]]')) {
    throw 'As janelas originais nao foram identificadas. Nenhum arquivo foi alterado.'
}

$novo = @'
  // qi-janelas-barras-arrastaveis
  const estiloJanelaBarras = document.createElement("style");
  estiloJanelaBarras.textContent = `
    #qi-ajustes-contexto-barra{width:min(25rem,calc(100vw - 24px));padding:16px;max-height:calc(100dvh - 24px);color-scheme:dark}
    #qi-ajustes-contexto-barra::backdrop{background:transparent}
    #qi-ajustes-contexto-barra .qi-ajustes-cab{touch-action:none;user-select:none;cursor:grab;margin-bottom:10px}
    #qi-ajustes-contexto-barra .qi-ajustes-cab:active{cursor:grabbing}
    #qi-ajustes-contexto-barra .qi-ajustes-cab h2{margin:0!important}
    #qi-ajustes-contexto-barra .qi-ajustes-cab button{cursor:pointer}
    #qi-ajustes-contexto-barra fieldset{margin:8px 0;padding:8px;gap:4px;min-width:0}
    #qi-ajustes-contexto-barra form label{margin:2px 0}
    #qi-ajustes-contexto-barra form > label,
    #qi-ajustes-contexto-barra label:has([type=checkbox]){display:flex;justify-content:flex-start;align-items:center;gap:8px}
    #qi-ajustes-contexto-barra input[type=color]{width:44px;padding:2px}
    #qi-ajustes-contexto-barra .qi-actions{margin-top:8px}
    #qi-ajustes-contexto-barra [type=submit]{background:var(--qi-accent,#16c9f3)!important;color:#101820!important}
    .qi-barra-configuravel{border-radius:14px!important}
    .qi-barra-configuravel.quiz-barra-personalizada{
      width:var(--quiz-barra-largura,100%);margin-inline:auto;
      min-height:var(--quiz-barra-altura,0);
      background:var(--quiz-barra-fundo)!important;
      border-color:var(--quiz-barra-borda)!important;
    }
    .qi-barra-configuravel.quiz-barra-personalizada button{background:var(--quiz-barra-botoes)!important}
    .qi-barra-configuravel.qi-barra-compacta{padding-block:6px!important}
    #qi-home-clima.qi-barra-compacta #arenaWeather > summary{padding-block:6px!important}
    .qi-barra-configuravel.qi-barra-botoes-maiores button{min-height:48px!important}
    #qi-home-clima.quiz-barra-sem-movimento .arena-weather-graphic{animation:none!important}
    @media(prefers-reduced-motion:no-preference){
      :root:not(.reduce-motion) #qi-home-clima.qi-barra-pulso .arena-weather-graphic{
        animation:qi-barra-pulso var(--quiz-barra-ciclo,2s) ease-in-out infinite;
      }
    }
    @keyframes qi-barra-pulso{50%{transform:scale(1.13)}}
  `;
  document.head.append(estiloJanelaBarras);

  const controles = "button,a,input,select,textarea,[contenteditable]";
  let arraste;
  let comecouFora = false;
  let bloqueiaFecharAte = 0;

  function foraDaJanela(evento) {
    if (evento.target !== ajustesBarra) return false;
    const area = ajustesBarra.getBoundingClientRect();
    return evento.clientX < area.left || evento.clientX >= area.right ||
      evento.clientY < area.top || evento.clientY >= area.bottom;
  }
  function posicionarJanela(x, y) {
    const area = ajustesBarra.getBoundingClientRect();
    const largura = document.documentElement.clientWidth;
    const altura = document.documentElement.clientHeight;
    ajustesBarra.style.inset = "auto";
    ajustesBarra.style.margin = "0";
    ajustesBarra.style.left = Math.max(0, Math.min(x, largura - area.width)) + "px";
    ajustesBarra.style.top = Math.max(0, Math.min(y, altura - area.height)) + "px";
  }
  ajustesBarra.addEventListener("pointerdown", evento => {
    if (!evento.isPrimary || evento.button !== 0) return;
    comecouFora = foraDaJanela(evento);
    const cabecalho = evento.target.closest(".qi-ajustes-cab");
    if (!cabecalho || evento.target.closest(controles)) return;
    const area = ajustesBarra.getBoundingClientRect();
    arraste = {id:evento.pointerId, x:evento.clientX - area.left, y:evento.clientY - area.top};
    cabecalho.setPointerCapture(evento.pointerId);
    evento.preventDefault();
  });
  ajustesBarra.addEventListener("pointermove", evento => {
    if (arraste?.id === evento.pointerId) {
      posicionarJanela(evento.clientX - arraste.x, evento.clientY - arraste.y);
    }
  });
  for (const nome of ["pointerup", "pointercancel", "lostpointercapture"]) {
    ajustesBarra.addEventListener(nome, evento => {
      if (arraste?.id !== evento.pointerId) return;
      arraste = undefined;
      bloqueiaFecharAte = Date.now() + 250;
    });
  }
  ajustesBarra.addEventListener("click", evento => {
    if (comecouFora && foraDaJanela(evento) && Date.now() >= bloqueiaFecharAte) ajustesBarra.close();
    comecouFora = false;
  });
  window.addEventListener("resize", () => {
    if (!ajustesBarra.open || !ajustesBarra.style.left) return;
    const area = ajustesBarra.getBoundingClientRect();
    posicionarJanela(area.left, area.top);
  });

  function aplicarAparenciaBarra(barra, dados) {
    const estilo = {...dados};
    if (dados.usarFundo === false) delete estilo.fundo;
    if (dados.usarBotoes === false) delete estilo.botoes;
    estilo.movimento = dados.movimento !== "off" && dados.movimento !== false;
    for (const [nome] of regrasAjustes) barra.style.removeProperty("--quiz-barra-" + nome);
    aplicarAjustes(barra, Object.keys(dados).length ? estilo : {});
    barra.classList.toggle("qi-barra-compacta", dados.compacto === true);
    barra.classList.toggle("qi-barra-botoes-maiores", dados.grandes === true);
    barra.classList.toggle("qi-barra-pulso", dados.movimento === "pulse");
  }

  function abrirAjustesBarra(barra, chave, titulo) {
    if (ajustesBarra.open || document.querySelector("dialog[open]")) return false;
    const eClima = barra === clima;
    const faixaTopo = eClima || barra === faixa;
    const atual = lerAjustes()[chave] || {};
    const campos = regrasAjustes.slice(0, eClima ? regrasAjustes.length : 5);

    ajustesBarra.innerHTML = '<div class="qi-ajustes-cab"><h2 id="qi-ajustes-contexto-titulo"></h2>' +
      '<button type="button" class="qi-button" aria-label="Fechar">&times;</button></div>' +
      '<form><fieldset><legend>Apar&ecirc;ncia e conte&uacute;do</legend></fieldset>' +
      '<div class="qi-actions"><button class="qi-button" type="submit">Salvar ajustes</button>' +
      '<button class="qi-button" type="button" data-restaurar>Restaurar padr&atilde;o</button></div>' +
      '<p role="status"></p></form>';
    ajustesBarra.querySelector("h2").textContent = titulo;
    ajustesBarra.querySelector(".qi-ajustes-cab button").onclick = () => ajustesBarra.close();

    const form = ajustesBarra.querySelector("form");
    const aparencia = form.querySelector("fieldset");
    const grupo = texto => {
      const caixa = document.createElement("fieldset");
      const legenda = document.createElement("legend");
      legenda.textContent = texto;
      caixa.append(legenda);
      return caixa;
    };
    const dimensoes = grupo("Dimens\u00f5es");
    const icone = grupo("\u00cdcone da previs\u00e3o");
    const caixas = [];
    function checkbox(destino, nome, texto, marcado) {
      const rotulo = document.createElement("label");
      const entrada = document.createElement("input");
      entrada.type = "checkbox";
      entrada.name = nome;
      entrada.checked = marcado;
      rotulo.append(entrada, texto);
      destino.append(rotulo);
      return entrada;
    }
    if (faixaTopo) {
      const fixacao = document.createElement("div");
      checkbox(fixacao, "fixar", "Fixar as duas faixas do topo", fixado);
      form.prepend(fixacao);
    }
    for (const [nome, rotulo, tipo, padrao, min, max] of campos) {
      const linha = document.createElement("label");
      linha.textContent = rotulo;
      const entrada = document.createElement("input");
      entrada.name = nome;
      entrada.type = tipo;
      if (tipo === "number") {
        entrada.min = min;
        entrada.max = max;
        entrada.required = true;
      }
      entrada.value = atual[nome] ?? padrao;
      linha.append(entrada);
      if (nome === "fundo" || nome === "botoes") {
        const opcao = nome === "fundo" ? "usarFundo" : "usarBotoes";
        const texto = nome === "fundo" ? "Personalizar fundo" : "Personalizar bot\u00f5es";
        const caixa = checkbox(aparencia, opcao, texto, atual[opcao] ?? Boolean(atual[nome]));
        caixas.push(caixa);
        const atualizar = () => { entrada.disabled = !caixa.checked; };
        caixa.addEventListener("change", atualizar);
        atualizar();
      }
      const destino = nome === "icone" || nome === "ciclo" ? icone : tipo === "number" ? dimensoes : aparencia;
      destino.append(linha);
    }
    caixas.push(
      checkbox(aparencia, "compacto", "Espa\u00e7amento compacto", atual.compacto === true),
      checkbox(aparencia, "grandes", "Bot\u00f5es maiores", atual.grandes === true)
    );
    aparencia.after(dimensoes);
    if (eClima) {
      const linha = document.createElement("label");
      const movimento = document.createElement("select");
      movimento.name = "movimento";
      movimento.add(new Option("Natural", "natural"));
      movimento.add(new Option("Pulsar", "pulse"));
      movimento.add(new Option("Sem anima\u00e7\u00e3o", "off"));
      movimento.value = atual.movimento === false ? "off" : atual.movimento === "pulse" || atual.movimento === "off" ? atual.movimento : "natural";
      linha.append("Movimento", movimento);
      icone.append(linha);
      dimensoes.after(icone);
    }
    function gravar(dados) {
      const todos = lerAjustes();
      if (dados) todos[chave] = dados;
      else delete todos[chave];
      try {
        localStorage.setItem(cacheAjustesBarras, JSON.stringify(todos));
        return true;
      } catch {
        form.querySelector("[role=status]").textContent = "O navegador n\u00e3o conseguiu salvar os ajustes.";
        return false;
      }
    }
    form.querySelector("[data-restaurar]").onclick = () => {
      if (!gravar(null)) return;
      aplicarAparenciaBarra(barra, {});
      ajustesBarra.close();
    };
    form.onsubmit = evento => {
      evento.preventDefault();
      const dados = Object.fromEntries(campos.map(([nome, , tipo]) => [
        nome, tipo === "number" ? form.elements[nome].valueAsNumber : form.elements[nome].value
      ]));
      for (const caixa of caixas) dados[caixa.name] = caixa.checked;
      if (eClima) dados.movimento = form.elements.movimento.value;
      if (!gravar(dados)) return;
      aplicarAparenciaBarra(barra, dados);
      if (faixaTopo && form.elements.fixar.checked !== fixado) fixar.click();
      ajustesBarra.close();
    };

    for (const propriedade of ["inset", "margin", "left", "top"]) {
      ajustesBarra.style.removeProperty(propriedade);
    }
    comecouFora = false;
    bloqueiaFecharAte = 0;
    ajustesBarra.showModal();
    return true;
  }

  const barrasPreparadas = new WeakSet();
  function prepararBarra(barra, chave, titulo) {
    if (!barra || barrasPreparadas.has(barra)) return;
    barrasPreparadas.add(barra);
    barra.classList.add("qi-barra-configuravel");
    if (!barra.hasAttribute("tabindex")) barra.tabIndex = 0;
    barra.setAttribute("aria-keyshortcuts", "Shift+F10");
    aplicarAparenciaBarra(barra, lerAjustes()[chave] || {});
    let toque, timer, bloquearAte = 0;
    const cancelar = () => { clearTimeout(timer); toque = undefined; };
    const interativo = evento => evento.target.closest(controles) ||
      (barra !== clima && evento.target.closest("summary"));
    barra.addEventListener("contextmenu", evento => {
      if (evento.defaultPrevented || interativo(evento)) return;
      if (abrirAjustesBarra(barra, chave, titulo) || Date.now() < bloquearAte) evento.preventDefault();
    });
    barra.addEventListener("keydown", evento => {
      if (interativo(evento)) return;
      if (evento.key !== "ContextMenu" && !(evento.shiftKey && evento.key === "F10")) return;
      if (abrirAjustesBarra(barra, chave, titulo)) evento.preventDefault();
    });
    barra.addEventListener("pointerdown", evento => {
      if (evento.pointerType !== "touch" || !evento.isPrimary || interativo(evento)) return;
      cancelar();
      toque = {x:evento.clientX, y:evento.clientY};
      timer = setTimeout(() => {
        if (abrirAjustesBarra(barra, chave, titulo)) bloquearAte = Date.now() + 700;
      }, 600);
    });
    barra.addEventListener("pointermove", evento => {
      if (toque && Math.hypot(evento.clientX - toque.x, evento.clientY - toque.y) > 10) cancelar();
    });
    for (const nome of ["pointerup", "pointercancel", "pointerleave"]) barra.addEventListener(nome, cancelar);
    barra.addEventListener("click", evento => {
      if (Date.now() >= bloquearAte) return;
      evento.preventDefault();
      evento.stopImmediatePropagation();
    }, true);
  }

  prepararBarra(clima, "clima", "Previs\u00e3o do tempo");
  prepararBarra(faixa, "provas", "Faixa de avalia\u00e7\u00f5es ativas");
  prepararBarra(painel, "qi-home-resumo", "Avalia\u00e7\u00f5es ativas");
  const adicionais = [["qi-favoritos", "Meus atalhos"], ["qi-agenda", "Agenda docente"]];
  function prepararAdicionais() {
    for (const [id, titulo] of adicionais) prepararBarra(document.getElementById(id), id, titulo);
  }
  prepararAdicionais();
  const seletorAdicionais = "#qi-favoritos, #qi-agenda";
  new MutationObserver(registros => {
    if (registros.some(registro => [...registro.addedNodes].some(no =>
        no.nodeType === 1 && (no.matches(seletorAdicionais) || no.querySelector(seletorAdicionais))))) {
      prepararAdicionais();
    }
  }).observe(atalhos.closest(".qi-shell"), {childList:true, subtree:true});

'@

$quebra = if ($html.Contains("`r`n")) { "`r`n" } else { "`n" }
$novo = ($novo -split '\r?\n') -join $quebra
$ajustado = $html.Substring(0, $a) + $novo + $quebra + $html.Substring($b)
[IO.File]::WriteAllText($arquivo, $ajustado, $utf8)
Write-Host 'Janelas das barras atualizadas no painel.html.' -ForegroundColor Green