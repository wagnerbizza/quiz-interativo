$ErrorActionPreference = 'Stop'
$arquivo = Join-Path $PSScriptRoot 'painel.html'
$bytes = [IO.File]::ReadAllBytes($arquivo)
$bom = $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
$utf8 = [Text.UTF8Encoding]::new($bom, $true)
$html = [IO.File]::ReadAllText($arquivo, $utf8)
if ($html.Contains('qi-organizar-nos-titulos-v1')) {
    Write-Host 'Ajuste ja aplicado.'
    return
}
if (-not $html.Contains('qi-organizador-barras') -or [regex]::Matches($html, '(?im)^\s*</head>\s*$').Count -ne 1) {
    throw 'O painel esperado nao foi localizado. Nenhum arquivo foi alterado.'
}
$estilo = @'
<style id="qi-organizar-nos-titulos-v1">
  .qi-titulo-com-organizador {display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap}
  .qi-titulo-com-organizador > :is(h1,h2) {flex:1 1 16rem;min-width:0}
  .qi-ajuda-organizar-titulo {color:var(--qi-muted,#aab8c4);margin:6px 0 12px;line-height:1.45}
  .qi-titulo-com-organizador .qi-acoes-barras {margin-inline-start:auto}
  @media print {.qi-ajuda-organizar-titulo {display:none!important}}
</style>
<script>
document.addEventListener("DOMContentLoaded", () => {
  const container = document.querySelector(".container");
  if (!container) return;
  const cabecalhos = new WeakMap();
  let agendado = false;

  function atualizarTitulo() {
    const acoes = container.querySelector(".qi-acoes-barras");
    const geral = container.querySelector(".qi-shell > .qi-heading");
    if (!acoes || !geral) return;
    const ativa = [...container.querySelectorAll(".qi-page:not([hidden]), .aba-conteudo:not(.hidden)")]
      .find(secao => secao.getClientRects().length);
    const titulo = ativa?.querySelector(":scope > h2, :scope > h1, :scope > .qi-titulo-com-organizador > :is(h1,h2)");
    const chave = titulo || geral;
    let destino = cabecalhos.get(chave);
    if (!destino) {
      const ajuda = document.createElement("p");
      ajuda.className = "qi-ajuda-organizar-titulo no-print";
      ajuda.textContent = "Em Organizar barras, use as setas para mudar a ordem e selecione Salvar organiza\u00e7\u00e3o. Para ajustar uma barra, clique com o bot\u00e3o direito, mantenha o dedo pressionado ou use Shift+F10 com a barra em foco.";
      let linha = geral;
      if (titulo) {
        linha = document.createElement("div");
        linha.className = "qi-titulo-com-organizador";
        titulo.before(linha);
        linha.append(titulo);
        linha.after(ajuda);
      } else {
        const tituloGeral = geral.querySelector("h1");
        if (tituloGeral) tituloGeral.after(ajuda);
        else geral.prepend(ajuda);
      }
      destino = {linha, ajuda};
      cabecalhos.set(chave, destino);
    }
    for (const ajuda of container.querySelectorAll(".qi-ajuda-organizar-titulo")) {
      const ocultar = ajuda !== destino.ajuda;
      if (ajuda.hidden !== ocultar) ajuda.hidden = ocultar;
    }
    if (acoes.parentElement !== destino.linha) destino.linha.append(acoes);
  }

  const agendar = () => {
    if (agendado) return;
    agendado = true;
    requestAnimationFrame(() => { agendado = false; atualizarTitulo(); });
  };
  new MutationObserver(agendar).observe(container, {
    subtree:true, childList:true, attributes:true, attributeFilter:["class","hidden"]
  });
  window.addEventListener("hashchange", agendar);
  agendar();
}, {once:true});
</script>
'@
$quebra = if ($html.Contains("`r`n")) { "`r`n" } else { "`n" }
$estilo = ($estilo -split '\r?\n') -join $quebra
$posicao = [regex]::Match($html, '(?im)^[ \t]*</head>[ \t]*\r?$').Index
[IO.File]::WriteAllText($arquivo, $html.Insert($posicao, $estilo + $quebra), $utf8)
Write-Host 'Organizar barras instalado nas telas do painel no painel.html.' -ForegroundColor Green
