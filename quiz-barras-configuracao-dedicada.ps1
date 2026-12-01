$ErrorActionPreference = 'Stop'
$caminho = Join-Path $PSScriptRoot 'painel.html'
$bytes = [IO.File]::ReadAllBytes($caminho)
$bom = $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
$encoding = [Text.UTF8Encoding]::new($bom, $true)
$html = [IO.File]::ReadAllText($caminho, $encoding)
if ($html.Contains('qi-ajustes-contexto-barra')) { Write-Host 'Ajuste ja aplicado.'; return }
$inicio = '  faixa.addEventListener("contextmenu", evento => {'
$fim = '  const cacheTopo = "quiz-topo-fixado";'
$ancora = '  function abrirProvasAtivas() {'
foreach ($trecho in @($inicio, $fim, $ancora)) {
    if ([regex]::Matches($html, [regex]::Escape($trecho)).Count -ne 1) {
        throw 'Versao diferente da esperada. Nenhum arquivo foi alterado.'
    }
}
$a = $html.IndexOf($inicio)
$z = $html.IndexOf($fim, $a)
$html = $html.Remove($a, $z - $a)
$bloco = @'
  const ajustesBarra = document.createElement("dialog");
  ajustesBarra.id = "qi-ajustes-contexto-barra";
  ajustesBarra.setAttribute("aria-labelledby", "qi-ajustes-contexto-titulo");
  document.body.append(ajustesBarra);
  const estiloBarras = document.createElement("style");
  estiloBarras.textContent = `
    #qi-informacoes-topo :is(.arena-weather-card,.qi-topo-provas){border-radius:14px}
    #qi-informacoes-topo [data-fixar-topo]{display:none!important}
    #qi-ajustes-contexto-barra{position:fixed;inset:0;margin:auto;width:min(30rem,calc(100% - 32px));max-width:none;max-height:calc(100dvh - 32px);overflow:auto;box-sizing:border-box;padding:20px;border:1px solid var(--qi-line,#344757);border-radius:16px;background:var(--qi-panel,#14202b);color:var(--qi-text,#edf5ff);box-shadow:0 16px 52px #0008}
    #qi-ajustes-contexto-barra::backdrop{background:#070d14b3}
    #qi-ajustes-contexto-barra .qi-ajustes-cab,#qi-ajustes-contexto-barra fieldset label{display:flex;align-items:center;justify-content:space-between;gap:12px}
    #qi-ajustes-contexto-barra fieldset{display:grid;gap:10px;margin:16px 0;padding:12px;border:1px solid var(--qi-line,#344757);border-radius:10px}
    #qi-ajustes-contexto-barra input[type=number]{width:6rem}
    #qi-informacoes-topo .qi-topo-provas.quiz-barra-personalizada,#qi-home-clima.quiz-barra-personalizada .arena-weather-card{box-sizing:border-box;width:var(--quiz-barra-largura);margin-inline:auto;background:var(--quiz-barra-fundo)!important;border-color:var(--quiz-barra-borda)!important}
    #qi-informacoes-topo .qi-topo-provas.quiz-barra-personalizada,#qi-home-clima.quiz-barra-personalizada #arenaWeather:not([open]) > summary{min-height:var(--quiz-barra-altura)!important}
    #qi-informacoes-topo .quiz-barra-personalizada button{background:var(--quiz-barra-botoes)!important}
    #qi-home-clima.quiz-barra-personalizada .arena-weather-graphic{font-size:var(--quiz-barra-icone)!important}
    #qi-home-clima.quiz-barra-personalizada .arena-weather-card{--arena-weather-icon-seconds:var(--quiz-barra-ciclo)}
    #qi-home-clima.quiz-barra-sem-movimento .arena-weather-graphic *{animation:none!important}
    #qi-ajustes-contexto-barra h2{margin:0 0 14px}
    #qi-ajustes-contexto-barra .qi-actions{display:flex;flex-wrap:wrap;gap:8px}
  `;
  document.head.append(estiloBarras);

  const cacheAjustesBarras = "quiz-aparencia-barras-topo-v1";
  const regrasAjustes = [
    ["borda","Cor da borda","color","#16c9f3"],
    ["fundo","Cor de fundo","color","#14202b"],
    ["botoes","Cor dos bot\u00f5es","color","#20313e"],
    ["largura","Largura (%)","number",100,65,100],
    ["altura","Altura m\u00ednima (px)","number",64,44,140],
    ["icone","Tamanho do \u00edcone (px)","number",42,18,60],
    ["ciclo","Segundos por ciclo","number",3,1,12],
  ];
  function lerAjustes() {
    try { return JSON.parse(localStorage.getItem(cacheAjustesBarras)) || {}; } catch (_) { return {}; }
  }
  function aplicarAjustes(barra, dados) {
    for (const [nome, , tipo, , min, max] of regrasAjustes) {
      const valor = dados[nome];
      if (tipo === "color" && /^#[0-9a-f]{6}$/i.test(valor)) barra.style.setProperty("--quiz-barra-" + nome, valor);
      if (tipo === "number" && Number.isFinite(valor)) {
        const unidade = nome === "largura" ? "%" : nome === "ciclo" ? "s" : "px";
        barra.style.setProperty("--quiz-barra-" + nome, Math.min(max, Math.max(min, valor)) + unidade);
      }
    }
    barra.classList.toggle("quiz-barra-personalizada", Object.keys(dados).length > 0);
    barra.classList.toggle("quiz-barra-sem-movimento", dados.movimento === false);
  }
  aplicarAjustes(clima, lerAjustes().clima || {});
  aplicarAjustes(faixa, lerAjustes().provas || {});

  function abrirAjustesBarra(eClima) {
    if (ajustesBarra.open || dialogoCor.open) return;
    const chave = eClima ? "clima" : "provas";
    const barra = eClima ? clima : faixa;
    const atual = lerAjustes()[chave] || {};
    ajustesBarra.innerHTML = '<div class="qi-ajustes-cab"><h2 id="qi-ajustes-contexto-titulo"></h2><button type="button" class="qi-button" aria-label="Fechar">&times;</button></div><form><label><input type="checkbox" name="fixar"> Fixar as barras do topo</label><fieldset><legend>Apar&ecirc;ncia e dimens&otilde;es</legend></fieldset><div class="qi-actions"><button class="qi-button" type="submit">Salvar</button></div></form>';
    ajustesBarra.querySelector("h2").textContent = eClima ? "Previs\u00e3o do tempo" : "Avalia\u00e7\u00f5es ativas";
    ajustesBarra.querySelector(".qi-ajustes-cab button").onclick = () => ajustesBarra.close();
    const form = ajustesBarra.querySelector("form");
    const campos = form.querySelector("fieldset");
    form.elements.fixar.checked = fixado;
    const configuracoes = regrasAjustes.slice(0, eClima ? regrasAjustes.length : 5);
    for (const [nome, titulo, tipo, padrao, min, max] of configuracoes) {
      const label = document.createElement("label");
      label.textContent = titulo;
      const input = document.createElement("input");
      input.name = nome;
      input.type = tipo;
      if (tipo === "number") { input.min = min; input.max = max; input.required = true; }
      input.value = atual[nome] ?? padrao;
      label.append(input);
      campos.append(label);
    }
    if (eClima) {
      const label = document.createElement("label");
      label.innerHTML = '<input type="checkbox" name="movimento"> Animar &iacute;cone';
      label.firstElementChild.checked = atual.movimento !== false;
      campos.append(label);
    }
    form.onsubmit = evento => {
      evento.preventDefault();
      const dados = Object.fromEntries(configuracoes.map(([nome, , tipo]) => [
        nome, tipo === "number" ? form.elements[nome].valueAsNumber : form.elements[nome].value
      ]));
      if (eClima) dados.movimento = form.elements.movimento.checked;
      try { localStorage.setItem(cacheAjustesBarras, JSON.stringify({...lerAjustes(), [chave]: dados})); } catch (_) {}
      aplicarAjustes(barra, dados);
      if (form.elements.fixar.checked !== fixado) fixar.click();
      ajustesBarra.close();
    };
    ajustesBarra.showModal();
  }

  for (const [barra, eClima] of [[clima, true], [faixa, false]]) {
    barra.tabIndex = 0;
    barra.setAttribute("aria-keyshortcuts", "Shift+F10");
    const abrir = () => abrirAjustesBarra(eClima);
    barra.addEventListener("contextmenu", evento => {
      if (evento.target.closest("input, select, textarea")) return;
      evento.preventDefault();
      abrir();
    });
    barra.addEventListener("keydown", evento => {
      if (evento.key !== "ContextMenu" && !(evento.shiftKey && evento.key === "F10")) return;
      if (evento.target.closest("input, select, textarea")) return;
      evento.preventDefault();
      abrir();
    });
    let toque, timer, bloquearAte = 0;
    const cancelar = () => { clearTimeout(timer); toque = null; };
    barra.addEventListener("pointerdown", evento => {
      if (evento.pointerType !== "touch" || !evento.isPrimary ||
          evento.target.closest("button, input, select, textarea, a")) return;
      toque = {x:evento.clientX, y:evento.clientY};
      timer = setTimeout(() => { bloquearAte = Date.now() + 700; abrir(); }, 600);
    });
    barra.addEventListener("pointermove", evento => {
      if (toque && Math.hypot(evento.clientX - toque.x, evento.clientY - toque.y) > 10) cancelar();
    });
    for (const evento of ["pointerup", "pointercancel", "pointerleave"]) barra.addEventListener(evento, cancelar);
    barra.addEventListener("click", evento => {
      if (Date.now() >= bloquearAte) return;
      evento.preventDefault();
      evento.stopImmediatePropagation();
    }, true);
  }
'@
$quebra = if ($html.Contains("`r`n")) { "`r`n" } else { "`n" }
$bloco = ($bloco -split '\r?\n') -join $quebra
[IO.File]::WriteAllText($caminho, $html.Replace($ancora, $bloco + $quebra + $ancora), $encoding)
Write-Host 'Barras arredondadas e menus de contexto instalados.' -ForegroundColor Green
