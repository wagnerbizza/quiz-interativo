$ErrorActionPreference = 'Stop'
$arquivo = Join-Path $PSScriptRoot 'painel.html'
$utf8 = [Text.UTF8Encoding]::new($false,$true)
$html = [IO.File]::ReadAllText($arquivo,$utf8)
if ($html.Contains('id="quiz-sinos-avaliacoes-e-rolagem"')) { Write-Host 'Ajuste ja instalado.'; return }
$nl = if ($html.Contains("`r`n")) { "`r`n" } else { "`n" }
function Trocar([string]$orig,[string]$antes,[string]$depois) {
    $antes = ($antes -split '\r?\n') -join $nl
    $depois = ($depois -split '\r?\n') -join $nl
    if ([regex]::Matches($orig,[regex]::Escape($antes)).Count -ne 1) { throw 'Trecho do painel diferente do esperado. Nenhum arquivo foi alterado.' }
    return $orig.Replace($antes,$depois)
}
$antes = @'
  let atualizarHorarios = [];
'@
$depois = @'
  const lembretesKey = "quiz-lembretes-avaliacoes-v1";
  const sinoQuiz = '<svg aria-hidden="true" width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9M10 21h4"/></svg>';
  function lerLembretesQuiz() {
    try {
      const saved = JSON.parse(localStorage.getItem(lembretesKey) || "{}");
      return saved && typeof saved === "object" && !Array.isArray(saved) ? saved : {};
    } catch { return {}; }
  }
  function arquivoCalendarioQuiz(evento, minutos) {
    const limpar = valor => String(valor).replace(/\\/g,"\\\\").replace(/\r\n|\r|\n/g,"\\n").replace(/[,;]/g,"\\$&");
    const data = valor => new Date(valor).toISOString().replace(/[-:]|\.\d{3}/g,"");
    const linhas = ["BEGIN:VCALENDAR","VERSION:2.0","PRODID:-//Quiz Interativo//Lembrete//PT-BR","BEGIN:VEVENT",
      "UID:" + encodeURIComponent(evento.id) + "@" + location.host,
      "DTSTAMP:" + data(Date.now()), "DTSTART:" + data(evento.quando),
      "SUMMARY:" + limpar(evento.titulo),
      "DESCRIPTION:" + limpar(new URL("./painel.html#inicio",location.href).href),
      "BEGIN:VALARM","TRIGGER:-PT" + minutos + "M","ACTION:DISPLAY",
      "DESCRIPTION:" + limpar(evento.titulo),"END:VALARM","END:VEVENT","END:VCALENDAR"];
    const encoder = new TextEncoder();
    return linhas.map(linha => {
      let bytes = 0, texto = "";
      for (const caractere of linha) {
        const tamanho = encoder.encode(caractere).length;
        if (bytes + tamanho > 75) { texto += "\r\n "; bytes = 1; }
        texto += caractere;
        bytes += tamanho;
      }
      return texto;
    }).join("\r\n") + "\r\n";
  }
  function abrirLembreteQuiz(evento, atualizar) {
    if (evento.quando <= Date.now() || document.getElementById("qi-lembrete-avaliacao-dialog")) return;
    const dialog = document.createElement("dialog");
    dialog.id = "qi-lembrete-avaliacao-dialog";
    dialog.className = "qi-card";
    dialog.setAttribute("aria-labelledby","qi-lembrete-avaliacao-titulo");
    dialog.innerHTML = `<form>
      <h2 id="qi-lembrete-avaliacao-titulo">Lembrete de avaliação</h2>
      <p data-lembrete-detalhe></p>
      <label>Antecedência <select name="minutos"><option value="5">5 minutos</option><option value="15" selected>15 minutos</option><option value="30">30 minutos</option><option value="60">1 hora</option></select></label>
      <p>A marcação fica neste navegador. Para receber o aviso, baixe e salve o evento no calendário. Para cancelar um aviso já importado, exclua o evento no calendário.</p>
      <p role="status"></p>
      <div class="qi-actions"><button type="button" class="qi-button" data-lembrete-marcar></button><button type="submit" class="qi-button primary">Baixar para o calendário</button><button type="button" class="qi-button" data-lembrete-fechar>Fechar</button></div>
    </form>`;
    dialog.querySelector("[data-lembrete-detalhe]").textContent = evento.titulo + " · " + horario.format(evento.quando);
    const form = dialog.querySelector("form");
    const marcar = form.querySelector("[data-lembrete-marcar]");
    const status = form.querySelector("[role=status]");
    const mostrarMarcacao = () => {
      const minutos = lerLembretesQuiz()[evento.id];
      marcar.textContent = minutos ? "Desmarcar no Quiz" : "Marcar no Quiz";
      if (minutos) form.elements.minutos.value = String(minutos);
    };
    mostrarMarcacao();
    marcar.onclick = () => {
      if (evento.quando <= Date.now()) { status.textContent = "O horário desta opção já passou."; atualizar(); return; }
      const dados = lerLembretesQuiz();
      const marcado = Boolean(dados[evento.id]);
      if (marcado) delete dados[evento.id]; else dados[evento.id] = Number(form.elements.minutos.value);
      try {
        localStorage.setItem(lembretesKey,JSON.stringify(dados));
        status.textContent = marcado ? "Marcação removida." : "Lembrete marcado no Quiz.";
        mostrarMarcacao();
        atualizar();
      } catch { status.textContent = "O navegador não conseguiu salvar a marcação."; }
    };
    form.onsubmit = event => {
      event.preventDefault();
      const minutos = Number(form.elements.minutos.value);
      if (evento.quando <= Date.now()) { status.textContent = "O horário desta opção já passou."; atualizar(); return; }
      if (![5,15,30,60].includes(minutos)) return;
      const url = URL.createObjectURL(new Blob([arquivoCalendarioQuiz(evento,minutos)],{type:"text/calendar;charset=utf-8"}));
      const link = document.createElement("a");
      link.href = url;
      link.download = "quiz-lembrete-avaliacao.ics";
      dialog.append(link);
      link.click();
      link.remove();
      setTimeout(() => URL.revokeObjectURL(url),60000);
      status.textContent = "Abra o arquivo baixado e salve o evento no calendário.";
    };
    form.querySelector("[data-lembrete-fechar]").onclick = () => dialog.close();
    dialog.addEventListener("close", () => dialog.remove(), {once:true});
    document.body.append(dialog);
    dialog.showModal();
  }
  let atualizarHorarios = [];
'@
$html = Trocar $html $antes $depois
$antes = @'
        const atualizarHorario = () => {
'@
$depois = @'
        const sino = document.createElement("button");
        sino.className = "qi-button qi-sino-avaliacao";
        sino.type = "button";
        sino.innerHTML = sinoQuiz + "<span></span>";
        let eventoLembrete = null;
        sino.onclick = () => { if (eventoLembrete) abrirLembreteQuiz(eventoLembrete,atualizarHorario); };
        const atualizarHorario = () => {
'@
$html = Trocar $html $antes $depois
$antes = @'
          const situacao = prazo && agora >= prazo ? "Prazo de entrada encerrado" :
'@
$depois = @'
          const abertura = inicio > agora && (!prazo || inicio < prazo);
          const quando = abertura ? inicio : prazo;
          const tipo = abertura ? "Início" : "Prazo de entrada";
          eventoLembrete = quando > agora ? {
            id: JSON.stringify([prova.escolaAtiva,prova.tipoAtividade,inicio,quando,tipo]),
            quando,
            titulo: tipo + " da avaliação · " + prova.escolaAtiva
          } : null;
          sino.hidden = !eventoLembrete;
          const marcado = Boolean(eventoLembrete && lerLembretesQuiz()[eventoLembrete.id]);
          sino.dataset.marcado = String(marcado);
          sino.querySelector("span").textContent = marcado ? "Lembrete marcado" : "Lembrar " + (abertura ? "do início" : "do prazo");
          const situacao = prazo && agora >= prazo ? "Prazo de entrada encerrado" :
'@
$html = Trocar $html $antes $depois
$antes = @'
        item.append(escola, detalhes, janela, duracao);
'@
$depois = @'
        item.append(escola, detalhes, janela, sino, duracao);
'@
$html = Trocar $html $antes $depois
$css = @'
<style id="quiz-sinos-avaliacoes-e-rolagem">
@media screen {
  #qi-rolagem:not([hidden]) { display:grid!important; grid-template-columns:minmax(0,1fr)!important; grid-auto-flow:row!important; flex-direction:column!important; }
  #qi-rolagem[hidden], .qi-sino-avaliacao[hidden] { display:none!important; }
  #qi-home-resumo .qi-sino-avaliacao:not([hidden]) { display:inline-flex; align-items:center; gap:8px; min-height:44px!important; margin-block:6px; }
  #qi-home-resumo .qi-sino-avaliacao[data-marcado="true"] { border-color:var(--qi-accent)!important; color:var(--qi-accent)!important; }
  #qi-lembrete-avaliacao-dialog { width:min(34rem,calc(100vw - 24px)); max-height:calc(100dvh - 24px); overflow:auto; box-sizing:border-box; }
  #qi-lembrete-avaliacao-dialog .qi-actions { display:flex; flex-wrap:wrap; gap:8px; }
}
@media screen and (max-width:520px) {
  #qi-home-resumo .qi-sino-avaliacao:not([hidden]) { width:100%; justify-content:center; }
}
</style>
'@
$pos = $html.LastIndexOf('</body>', [StringComparison]::OrdinalIgnoreCase)
if ($pos -lt 0) { throw 'Fim do painel nao localizado.' }
$backup = Join-Path ([IO.Path]::GetTempPath()) ('quiz-painel-antes-lembretes-' + [Guid]::NewGuid().ToString('N') + '.html')
[IO.File]::Copy($arquivo,$backup)
[IO.File]::WriteAllText($arquivo,$html.Insert($pos,$css + $nl),$utf8)
Write-Host "Sinos e setas do Quiz atualizados. Backup: $backup"
