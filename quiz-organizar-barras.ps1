$ErrorActionPreference = 'Stop'
$caminho = Join-Path $PSScriptRoot 'painel.html'
$bytes = [IO.File]::ReadAllBytes($caminho)
$bom = $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
$encoding = [Text.UTF8Encoding]::new($bom, $true)
$original = [IO.File]::ReadAllText($caminho, $encoding)
if ($original.Contains('qi-organizador-barras-titulo')) { Write-Host 'Organizador ja instalado.'; return }
$ancora = '  const faixa = topo.querySelector(".qi-topo-provas");'
if ([regex]::Matches($original, [regex]::Escape($ancora)).Count -ne 1) {
    throw 'Versao diferente da esperada. Nenhum arquivo foi alterado.'
}
$bloco = @'
  const ordemBarras = [
    ["clima", "Previsão do tempo", clima],
    ["provas", "Avaliações ativas", faixa]
  ];
  const chaveOrdemBarras = "quiz-ordem-barras-topo-v1";
  const organizar = document.createElement("button");
  organizar.type = "button";
  organizar.className = "qi-button";
  organizar.textContent = "Organizar barras";
  const acoesBarras = document.createElement("div");
  acoesBarras.className = "qi-actions no-print";
  acoesBarras.append(organizar);
  topo.before(acoesBarras);

  const organizador = document.createElement("dialog");
  organizador.id = "qi-organizador-barras";
  organizador.setAttribute("aria-labelledby", "qi-organizador-barras-titulo");
  organizador.innerHTML = '<h2 id="qi-organizador-barras-titulo">Organizar barras</h2><p>A ordem fica salva neste navegador.</p><ol></ol><form method="dialog"><button class="qi-button">Fechar</button></form>';
  document.body.append(organizador);
  const itensBarras = organizador.querySelector("ol");
  let ordemSalva;
  try { ordemSalva = JSON.parse(localStorage.getItem(chaveOrdemBarras)); } catch (_) {}
  if (Array.isArray(ordemSalva) && ordemSalva.length === 2 && ordemSalva[0] === "provas" && ordemSalva[1] === "clima") ordemBarras.reverse();

  function aplicarOrdemBarras() {
    for (const [, , barra] of ordemBarras) topo.append(barra);
  }
  function mostrarOrdemBarras() {
    itensBarras.replaceChildren();
    ordemBarras.forEach(([id, nome], indice) => {
      const item = document.createElement("li");
      item.textContent = nome + " ";
      for (const [passo, texto] of [[-1,"Subir"], [1,"Descer"]]) {
        const destino = indice + passo;
        const botao = document.createElement("button");
        botao.type = "button";
        botao.className = "qi-button";
        botao.dataset.barra = id;
        botao.textContent = texto;
        botao.setAttribute("aria-label", texto + " " + nome);
        botao.disabled = destino < 0 || destino >= ordemBarras.length;
        botao.onclick = () => {
          [ordemBarras[indice], ordemBarras[destino]] = [ordemBarras[destino], ordemBarras[indice]];
          try { localStorage.setItem(chaveOrdemBarras, JSON.stringify(ordemBarras.map(([chave]) => chave))); } catch (_) {}
          aplicarOrdemBarras();
          mostrarOrdemBarras();
          itensBarras.querySelector('button[data-barra="' + id + '"]:not(:disabled)')?.focus();
        };
        item.append(botao);
      }
      itensBarras.append(item);
    });
  }
  aplicarOrdemBarras();
  organizar.onclick = () => {
    mostrarOrdemBarras();
    organizador.showModal();
  };
'@
$quebra = if ($original.Contains("`r`n")) { "`r`n" } else { "`n" }
$bloco = ($bloco -split '\r?\n') -join $quebra
[IO.File]::WriteAllText($caminho, $original.Replace($ancora, $ancora + $quebra + $bloco), $encoding)
Write-Host 'Organizador de barras instalado.' -ForegroundColor Green
