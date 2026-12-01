$ErrorActionPreference = 'Stop'
$caminho = Join-Path $PSScriptRoot 'painel.html'
$bytes = [IO.File]::ReadAllBytes($caminho)
$bom = $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
$utf8 = [Text.UTF8Encoding]::new($bom, $true)
$html = [IO.File]::ReadAllText($caminho, $utf8)
if ($html.Contains('quiz-barra-form-v3')) { Write-Host 'Ajuste ja instalado.'; return }
$inicio = '  function prepararBarrasAdicionais() {
    for (const extra of document.querySelectorAll("#qi-home-resumo, #qi-favoritos, #qi-agenda")) {
      if (extra.classList.contains("quiz-barra-extra")) continue;
      extra.classList.add("quiz-barra-extra");
      extra.tabIndex = 0;
      extra.setAttribute("aria-keyshortcuts", "Shift+F10");
      estiloBarraV2(extra, lerAjustes()[extra.id] || {});
      const controle = evento => evento.target.closest("button,input,select,textarea,a,summary");
      extra.addEventListener("contextmenu", evento => {
        if (evento.defaultPrevented || controle(evento)) return;
        evento.preventDefault();
        abrirAjustesBarra(false, extra);
      });
      extra.addEventListener("keydown", evento => {
        if (evento.target !== extra || !(evento.key === "ContextMenu" || evento.shiftKey && evento.key === "F10")) return;
        evento.preventDefault();
        abrirAjustesBarra(false, extra);
      });
      let toque, timer;
      const cancelar = () => { clearTimeout(timer); toque = null; };
      extra.addEventListener("pointerdown", evento => {
        if (evento.pointerType !== "touch" || !evento.isPrimary || controle(evento)) return;
        toque = [evento.clientX, evento.clientY];
        timer = setTimeout(() => abrirAjustesBarra(false, extra), 600);
      });
      extra.addEventListener("pointermove", evento => {
        if (toque && Math.hypot(evento.clientX - toque[0], evento.clientY - toque[1]) > 10) cancelar();
      });
      for (const nome of ["pointerup","pointercancel","pointerleave"]) extra.addEventListener(nome, cancelar);
    }
  }
  prepararBarrasAdicionais();
  const observarBarras = new MutationObserver(registros => {
    if (registros.some(registro => Array.from(registro.addedNodes).some(no => no.nodeType === 1 &&
        (no.matches("#qi-home-resumo, #qi-favoritos, #qi-agenda") || no.querySelector("#qi-home-resumo, #qi-favoritos, #qi-agenda"))))) prepararBarrasAdicionais();
  });
  observarBarras.observe(document.querySelector(".qi-shell"), {childList:true, subtree:true});

  function abrirAjustesBarra(eClima, extra) {'
$fim = '  for (const [barra, eClima] of [[clima, true], [faixa, false]]) {'
foreach ($marca in @($inicio, $fim)) {
    if ([regex]::Matches($html, [regex]::Escape($marca)).Count -ne 1) {
        throw 'A janela de configuracao instalada difere da esperada. Nenhum arquivo foi alterado.'
    }
}
$a = $html.IndexOf($inicio)
$b = $html.IndexOf($fim, $a)
if ($b -lt 0) { throw 'Bloco inesperado. Nenhum arquivo foi alterado.' }
$novo = @'
  const estiloFormularioBarra = document.createElement("style");
  estiloFormularioBarra.textContent = `
    #qi-ajustes-contexto-barra.quiz-barra-form-v3{width:min(25rem,calc(100% - 24px));padding:18px;background:#14202b;color:#edf5ff;color-scheme:dark}
    #qi-ajustes-contexto-barra.quiz-barra-form-v3::backdrop{background:transparent}
    #qi-ajustes-contexto-barra .qi-ajustes-cab{margin:0 0 12px}
    #qi-ajustes-contexto-barra .qi-ajustes-cab h2{margin:0;font-size:1.35rem;line-height:1.2}
    #qi-ajustes-contexto-barra .qi-ajustes-cab button{background:transparent;border-color:transparent}
    #qi-ajustes-contexto-barra .quiz-barra-form-v3-check{display:inline-flex;justify-content:flex-start;align-items:center;gap:7px;margin:0}
    #qi-ajustes-contexto-barra input[type=checkbox]{margin:0;width:1.1rem;height:1.1rem;accent-color:#16c9f3}
    #qi-ajustes-contexto-barra input[type=color]{width:2.9rem;height:1.8rem;min-height:0;padding:2px;background:#101a23;border:1px solid #c6d2dc;border-radius:5px}
    #qi-ajustes-contexto-barra fieldset{min-width:0;gap:6px;margin:8px 0;padding:8px;border:1px solid #52606b;border-radius:2px}
    #qi-ajustes-contexto-barra fieldset fieldset{margin:2px 0 0}
    #qi-ajustes-contexto-barra small{display:block;margin:8px 0 12px;color:#acc0d1}
    #qi-ajustes-contexto-barra input[type=number]{width:4.5rem;min-height:0;padding:6px}
    #qi-ajustes-contexto-barra select{width:100%;min-height:0;padding:6px}
    #qi-ajustes-contexto-barra [type=submit]{background:#16c9f3;color:#061823}
    #qi-informacoes-topo .quiz-barra-compacta :is(.arena-weather-card summary),#qi-informacoes-topo .qi-topo-provas.quiz-barra-compacta{padding-block:6px}
    #qi-informacoes-topo .quiz-barra-botoes-grandes button{min-height:44px;padding-inline:16px}
    #qi-home-clima.quiz-barra-sem-movimento .arena-weather-graphic,#qi-home-clima.quiz-barra-sem-movimento .arena-weather-graphic *{animation:none!important}
    .quiz-barra-extra{border-radius:14px}
    .quiz-barra-extra.quiz-barra-personalizada{box-sizing:border-box;width:var(--quiz-barra-largura,100%);margin-inline:auto;min-height:var(--quiz-barra-altura,0);border-color:var(--quiz-barra-borda)!important;background:var(--quiz-barra-fundo)!important}
    .quiz-barra-extra.quiz-barra-personalizada button{background:var(--quiz-barra-botoes)!important}
    .quiz-barra-extra.quiz-barra-compacta{padding-block:8px}
    .quiz-barra-extra.quiz-barra-botoes-grandes button{min-height:44px}
    @keyframes quiz-previsao-pulsar{50%{transform:scale(1.13)}}
    @media(prefers-reduced-motion:no-preference){
      html:not(.reduce-motion) #qi-home-clima.quiz-barra-pulsar .arena-weather-graphic{animation:quiz-previsao-pulsar var(--quiz-barra-ciclo,2s) ease-in-out infinite}
    }
  `;
  document.head.append(estiloFormularioBarra);
  ajustesBarra.classList.add("quiz-barra-form-v3");
  const foraDaJanela = evento => {
    const area = ajustesBarra.getBoundingClientRect();
    return evento.target === ajustesBarra && (evento.clientX < area.left ||
      evento.clientX >= area.right || evento.clientY < area.top || evento.clientY >= area.bottom);
  };
  let iniciouFora = false;
  ajustesBarra.addEventListener("pointerdown", evento => { iniciouFora = foraDaJanela(evento); });
  ajustesBarra.addEventListener("click", evento => {
    if (iniciouFora && foraDaJanela(evento)) ajustesBarra.close();
    iniciouFora = false;
  });

  function estiloBarraV2(barra, dados) {
    const ajustes = {...dados, movimento: dados.movimento !== "off" && dados.movimento !== false};
    if (dados.usarFundo === false) delete ajustes.fundo;
    if (dados.usarBotoes === false) delete ajustes.botoes;
    for (const [nome] of regrasAjustes) barra.style.removeProperty("--quiz-barra-" + nome);
    aplicarAjustes(barra, Object.keys(dados).length ? ajustes : {});
    barra.classList.toggle("quiz-barra-compacta", dados.compacto === true);
    barra.classList.toggle("quiz-barra-botoes-grandes", dados.grandes === true);
    barra.classList.toggle("quiz-barra-pulsar", dados.movimento === "pulse");
  }
  estiloBarraV2(clima, lerAjustes().clima || {});
  estiloBarraV2(faixa, lerAjustes().provas || {});

  function prepararBarrasAdicionais() {
    for (const extra of document.querySelectorAll("#qi-home-resumo, #qi-favoritos, #qi-agenda")) {
      if (extra.classList.contains("quiz-barra-extra")) continue;
      extra.classList.add("quiz-barra-extra");
      extra.tabIndex = 0;
      extra.setAttribute("aria-keyshortcuts", "Shift+F10");
      estiloBarraV2(extra, lerAjustes()[extra.id] || {});
      const controle = evento => evento.target.closest("button,input,select,textarea,a,summary");
      extra.addEventListener("contextmenu", evento => {
        if (evento.defaultPrevented || controle(evento)) return;
        evento.preventDefault();
        abrirAjustesBarra(false, extra);
      });
      extra.addEventListener("keydown", evento => {
        if (evento.target !== extra || !(evento.key === "ContextMenu" || evento.shiftKey && evento.key === "F10")) return;
        evento.preventDefault();
        abrirAjustesBarra(false, extra);
      });
      let toque, timer;
      const cancelar = () => { clearTimeout(timer); toque = null; };
      extra.addEventListener("pointerdown", evento => {
        if (evento.pointerType !== "touch" || !evento.isPrimary || controle(evento)) return;
        toque = [evento.clientX, evento.clientY];
        timer = setTimeout(() => abrirAjustesBarra(false, extra), 600);
      });
      extra.addEventListener("pointermove", evento => {
        if (toque && Math.hypot(evento.clientX - toque[0], evento.clientY - toque[1]) > 10) cancelar();
      });
      for (const nome of ["pointerup","pointercancel","pointerleave"]) extra.addEventListener(nome, cancelar);
    }
  }
  prepararBarrasAdicionais();
  const observarBarras = new MutationObserver(registros => {
    if (registros.some(registro => Array.from(registro.addedNodes).some(no => no.nodeType === 1 &&
        (no.matches("#qi-home-resumo, #qi-favoritos, #qi-agenda") || no.querySelector("#qi-home-resumo, #qi-favoritos, #qi-agenda"))))) prepararBarrasAdicionais();
  });
  observarBarras.observe(document.querySelector(".qi-shell"), {childList:true, subtree:true});

  function abrirAjustesBarra(eClima, extra) {
    if (ajustesBarra.open || dialogoCor.open) return;
    const chave = extra ? extra.id : eClima ? "clima" : "provas";
    const barra = extra || (eClima ? clima : faixa);
    const atual = lerAjustes()[chave] || {};
    const titulo = extra ? { "qi-home-resumo":"Avalia&ccedil;&otilde;es ativas", "qi-favoritos":"Meus atalhos", "qi-agenda":"Agenda docente" }[extra.id] : eClima ? "Previs&atilde;o do tempo" : "Avalia&ccedil;&otilde;es ativas";
    const caixa = (nome, texto) => '<label class="quiz-barra-form-v3-check"><input type="checkbox" name="' + nome + '">' + texto + '</label>';
    ajustesBarra.innerHTML = '<div class="qi-ajustes-cab"><h2 id="qi-ajustes-contexto-titulo">' + titulo +
      '</h2><button type="button" class="qi-button" aria-label="Fechar">&times;</button></div><form>' +
      caixa("fixar", "Fixar as barras no topo") + '<small>A fixa&ccedil;&atilde;o vale para as duas barras do topo.</small>' +
      '<fieldset data-aparencia><legend>Apar&ecirc;ncia e conte&uacute;do</legend></fieldset>' +
      '<div class="qi-actions"><button type="submit" class="qi-button">Salvar ajustes</button>' +
      '<button type="button" class="qi-button" data-restaurar>Restaurar padr&atilde;o</button></div></form>';
    ajustesBarra.querySelector(".qi-ajustes-cab button").onclick = () => ajustesBarra.close();
    const form = ajustesBarra.querySelector("form");
    const campos = form.querySelector("[data-aparencia]");
    const dimensoes = document.createElement("fieldset");
    dimensoes.innerHTML = "<legend>Dimens&otilde;es</legend>";
    const icone = document.createElement("fieldset");
    icone.innerHTML = "<legend>&Iacute;cone da previs&atilde;o</legend>";
    const configuracoes = regrasAjustes.slice(0, eClima ? regrasAjustes.length : 5);
    for (const [nome, texto, tipo, padrao, min, max] of configuracoes) {
      const opcional = nome === "fundo" || nome === "botoes";
      const linha = document.createElement(opcional ? "div" : "label");
      linha.style.cssText = "display:flex;align-items:center;justify-content:space-between;gap:8px";
      if (opcional) {
        linha.innerHTML = caixa(nome === "fundo" ? "usarFundo" : "usarBotoes",
          nome === "fundo" ? "Personalizar fundo" : "Personalizar bot&otilde;es");
      } else linha.textContent = texto;
      const input = document.createElement("input");
      input.name = nome;
      input.type = tipo;
      input.setAttribute("aria-label", texto);
      if (tipo === "number") { input.min = min; input.max = max; input.required = true; }
      input.value = atual[nome] ?? (nome === "icone" ? 50 : nome === "ciclo" ? 2 : padrao);
      linha.append(input);
      const grupo = nome === "icone" || nome === "ciclo" ? icone : tipo === "number" ? dimensoes : campos;
      grupo.append(linha);
    }
    campos.insertAdjacentHTML("beforeend", caixa("compacto", "Espa&ccedil;amento compacto") + caixa("grandes", "Bot&otilde;es maiores"));
    const extras = ["usarFundo", "usarBotoes", "compacto", "grandes"];
    if (extra) {
      form.elements.fixar.closest("label").remove();
      form.querySelector("small").remove();
    } else form.elements.fixar.checked = fixado;
    form.elements.usarFundo.checked = atual.usarFundo ?? Boolean(atual.fundo);
    form.elements.usarBotoes.checked = atual.usarBotoes ?? Boolean(atual.botoes);
    form.elements.compacto.checked = Boolean(atual.compacto);
    form.elements.grandes.checked = Boolean(atual.grandes);
    if (eClima) {
      icone.insertAdjacentHTML("beforeend", '<label for="quiz-barra-movimento">Movimento</label>' +
        '<select id="quiz-barra-movimento" name="movimento"><option value="natural">Natural</option>' +
        '<option value="pulse">Pulsar</option><option value="off">Sem anima&ccedil;&atilde;o</option></select>');
      campos.append(icone);
      form.elements.movimento.value = atual.movimento === false ? "off" :
        typeof atual.movimento === "string" ? atual.movimento : "natural";
    }
    campos.append(dimensoes);
    form.querySelector("[data-restaurar]").onclick = () => {
      const salvos = lerAjustes();
      delete salvos[chave];
      localStorage.setItem(cacheAjustesBarras, JSON.stringify(salvos));
      estiloBarraV2(barra, {});
      ajustesBarra.close();
    };
    form.onsubmit = evento => {
      evento.preventDefault();
      const dados = Object.fromEntries(configuracoes.map(([nome, , tipo]) => [
        nome, tipo === "number" ? form.elements[nome].valueAsNumber : form.elements[nome].value
      ]));
      for (const nome of extras) dados[nome] = form.elements[nome].checked;
      if (eClima) dados.movimento = form.elements.movimento.value;
      localStorage.setItem(cacheAjustesBarras, JSON.stringify({...lerAjustes(), [chave]:dados}));
      estiloBarraV2(barra, dados);
      if (!extra && form.elements.fixar.checked !== fixado) fixar.click();
      ajustesBarra.close();
    };
    iniciouFora = false;
    ajustesBarra.showModal();
  }

'@
$quebra = if ($html.Contains("`r`n")) { "`r`n" } else { "`n" }
$novo = ($novo -split '\r?\n') -join $quebra
[IO.File]::WriteAllText($caminho, $html.Substring(0,$a) + $novo + $quebra + $html.Substring($b), $utf8)
Write-Host 'Janelas das barras atualizadas no painel.html.' -ForegroundColor Green
