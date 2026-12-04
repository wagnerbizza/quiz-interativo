/* Camada de apresentação independente. Os controles originais continuam responsáveis pelo Firebase. */
(function(){'use strict';
const $=s=>document.querySelector(s),safe=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const normalize=s=>String(s||'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase();
const base={versao:1,titulo:'Quiz Interativo',subtitulo:'CENTRAL DE AVALIAÇÕES',marca:'WagnerBIZZA',logo:'',capa:'',cor:'',atualizadoEm:0};
let identity=base;try{identity={...base,...JSON.parse(localStorage.getItem('quiz_identidade_v1')||'{}')}}catch{};
function httpsImage(value) {
 try {
  const url = new URL(value);
  return url.protocol === 'https:' && !url.username && !url.password ? url.href : '';
 } catch { return ''; }
}
const hexColor = value => /^#[0-9a-f]{6}$/i.test(value || '') ? value : '';
function validIdentity(x){return {...base,titulo:String(x.titulo||base.titulo).slice(0,70),subtitulo:String(x.subtitulo||base.subtitulo).slice(0,90),marca:String(x.marca||base.marca).slice(0,60),logo:/^data:image\/(png|jpeg|webp);base64,[a-z0-9+/=]+$/i.test(x.logo||'')?String(x.logo):httpsImage(x.logo),capa:httpsImage(x.capa),cor:hexColor(x.cor),atualizadoEm:Number(x.atualizadoEm)||0}}
identity=validIdentity(identity);const panel=location.pathname.endsWith('painel.html'),login=location.pathname.endsWith('login.html');let page='';
const quizPalettes = { original: 'Cor do sistema', blue: 'Azul', violet: 'Roxo', amber: 'Âmbar' };
let quizPalette = 'original';
try {
 const saved = localStorage.getItem('quiz_ui_paleta');
 if (Object.hasOwn(quizPalettes, saved)) quizPalette = saved;
} catch {}

function applyPreferences(){
 const root = document.documentElement;
 const customColor = quizPalette === 'original' ? identity.cor : '';
 if (customColor) {
  const [red, green, blue] = customColor.slice(1).match(/../g).map(channel => {
   const value = parseInt(channel, 16) / 255;
   return value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4;
  });
  const luminance = 0.2126 * red + 0.7152 * green + 0.0722 * blue;
  root.style.setProperty('--qi-accent', customColor);
  root.style.setProperty('--qi-ink', luminance > 0.179 ? '#000' : '#fff');
 } else {
  root.style.removeProperty('--qi-accent');
  root.style.removeProperty('--qi-ink');
 }
document.documentElement.dataset.qiPalette=quizPalette;let theme='dark',scale=1;try{theme=localStorage.getItem('quiz_ui_tema')||'dark';scale=Number(localStorage.getItem('quiz_ui_escala'))||1}catch{}document.documentElement.dataset.qiTheme=theme;document.documentElement.style.setProperty('--qi-scale',String(scale));try{document.documentElement.dataset.qiContrast=String(localStorage.getItem('quiz_ui_contraste')==='1');document.documentElement.dataset.qiMotion=String(localStorage.getItem('quiz_ui_movimentos')==='1')}catch{}document.body.classList.toggle('light-mode',theme==='light')}
function paintIdentity(){
 applyPreferences();
 const pageTitle = panel ? 'Painel do Professor' : login ? 'Entrar' :
  location.pathname.endsWith('apresentacao.html') ? '' : 'Área do Aluno';
 document.title = pageTitle ? identity.titulo + ' • ' + pageTitle : identity.titulo;
 const defaultIcon = 'data:image/svg+xml,' + encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="7" fill="#151c23"/><path d="m16 5 11 11-11 11L5 16z M16 11l5 5-5 5-5-5z" fill="#19c7ed" fill-rule="evenodd"/></svg>'
 );
 let favicon = document.getElementById('qi-favicon');
 if (!favicon) {
  favicon = document.createElement('link');
  favicon.id = 'qi-favicon';
  favicon.rel = 'icon';
  favicon.referrerPolicy = 'no-referrer';
  document.head.append(favicon);
 }
 const icon = identity.logo || defaultIcon;
 if (favicon.getAttribute('href') !== icon) favicon.href = icon;
 if (location.pathname.endsWith('apresentacao.html')) {
  let cover = $('#qi-public-cover');
  if (!cover) {
   cover = document.createElement('img');
   cover.id = 'qi-public-cover';
   cover.alt = '';
   cover.referrerPolicy = 'no-referrer';
   $('.qi-header').after(cover);
  }
  cover.hidden = !identity.capa;
  cover.onerror = () => { cover.hidden = true; };
  if (identity.capa) cover.src = identity.capa;
  else cover.removeAttribute('src');
 }
document.querySelectorAll('[data-qi-title]').forEach(e=>e.textContent=identity.titulo);document.querySelectorAll('[data-qi-subtitle]').forEach(e=>e.textContent=identity.subtitulo);document.querySelectorAll('[data-qi-mark]').forEach(e=>e.textContent=identity.marca);document.querySelectorAll('.qi-logo').forEach(e=>{e.replaceChildren();if(identity.logo){const img=document.createElement('img');img.referrerPolicy='no-referrer';img.src=identity.logo;img.alt=identity.titulo;e.append(img)}else e.textContent='◈'});}
function feedback(msg){const el=$('#toast-notification');if(el){el.textContent=msg;el.style.display='block';setTimeout(()=>el.style.display='none',5000)}else alert(msg)}
function dialog(title,html){let d=$('#qi-dialog');if(!d){d=document.createElement('dialog');d.id='qi-dialog';d.className='qi-dialog';document.body.append(d)}d.innerHTML=`<header><h2>${safe(title)}</h2><button class="qi-button" type="button" data-qi-close aria-label="Fechar janela">×</button></header><div>${html}</div>`;d.showModal();return d}
const entries = [
 ['inicio','Início','Agenda, resumo e atalhos',''],
 ['escolas','Cadastro de escolas','Unidades, gestores e turmas','gestao'],
 ['questoes','Cadastrar e importar questões','Enunciados, alternativas, IA e gabaritos','questoes'],
 ['banco-dados','Catálogo de questões','Pesquisar, editar, revisar e organizar','questoes'],
 ['ativacao','Ativação de provas','Seleção, tempo, token e reembaralhamento','avaliacoes'],
 ['monitoramento','Acompanhar avaliações','Monitoramento, entrada atrasada e recuperação','acompanhamento'],
 ['relatorios','Resultados e relatórios','Notas, boletins, provas, certificados e exportações','resultados'],
 ['suporte','Backups e suporte','Cópias de relatórios, restauração, guia e demonstração','configuracoes'],
 ['conta','Minha conta e segurança','Perfil, senha e vínculo com Google','configuracoes'],
 ['identidade','Configurações do sistema','Logo, marca de autoria e nome do sistema','configuracoes']
];
const gruposPainel = [
 ['gestao','Cadastros','Escolas e configurações das turmas'],
 ['questoes','Questões','Cadastro, importação e catálogo'],
 ['avaliacoes','Avaliações','Preparação e publicação'],
 ['acompanhamento','Acompanhamento','Monitoramento e autorizações'],
 ['resultados','Relatórios','Resultados, documentos e exportações'],
 ['configuracoes','Configurações e suporte','Identidade, conta e backups']
];
function navigate(id){const original=$('.btn-aba[data-aba="aba-'+id+'"]');if(original){original.click();document.querySelectorAll('.qi-page').forEach(e=>e.hidden=true);setCurrent(id);return}if(id==='inicio'){showCustom('inicio');return}if(id==='identidade'){showIdentity();return}if(id==='conta'){showAccount();return}if(id==='suporte'){showSupport();return}}
function showCustom(id){const escola=$('.btn-aba[data-aba="aba-escolas"]');if(escola)escola.click();document.querySelectorAll('.aba-conteudo').forEach(e=>e.classList.add('hidden'));document.querySelectorAll('.btn-aba').forEach(e=>e.classList.remove('active'));document.querySelectorAll('.qi-page').forEach(e=>e.hidden=e.id!=='qi-'+id);if(id==='inicio'){refreshOverview();history.replaceState(null,'','#inicio')}setCurrent(id)}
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
function refreshOverview(){const api=window.quizResumoInterface;const r=typeof api==='function'?api():{escolas:null,questoes:null,resultados:null};for(const [id,key]of [['schools','escolas'],['questions','questoes'],['reports','resultados']]){const el=$('#qi-stat-'+id);if(el)el.textContent=r[key]===null?'—':Number(r[key]).toLocaleString('pt-BR')}}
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
function shell(){const container=$('.container');if(!container)return;const nav=$('#barra-navegacao-abas');if(nav)nav.classList.add('qi-has-menu');const s=document.createElement('section');s.className='qi-shell';s.innerHTML=`<div class="qi-heading"><div><span class="qi-kicker">SEU ESPAÇO DE GESTÃO</span><h1>Painel do Professor</h1></div><span class="qi-pill">Avaliações e aprendizagem</span></div><nav class="qi-quick-links" aria-label="Atalhos do painel"><button type="button" class="qi-button" data-qi-page="inicio">Início</button><button type="button" class="qi-button" data-qi-page="monitoramento">Acompanhar avaliações</button><button type="button" class="qi-button" data-qi-page="relatorios">Resultados e relatórios</button><button type="button" class="qi-button" data-qi-page="suporte">Backups e suporte</button></nav><div class="qi-search"><label for="qi-function-search">O que você quer fazer?</label><input type="search" id="qi-function-search" aria-label="Buscar função no sistema" placeholder="Encontre uma função: escola, prova, recuperação, relatório…"><button type="button" class="qi-button" id="qi-clear-search">Limpar busca</button></div><div id="qi-search-results" class="qi-search-results" aria-live="polite"></div><nav class="qi-menus" aria-label="Áreas do Quiz">${gruposPainel.map(([g,t,d])=>`<details data-qi-group="${g}"><summary><span><b>${t}</b><small>${d}</small></span><span class="qi-disclosure-action" aria-hidden="true"><span class="qi-closed-label">Ver opções</span><span class="qi-open-label">Fechar</span><svg class="qi-chevron" width="18" height="18" viewBox="0 0 24 24" fill="none" focusable="false"><path d="m8 5 7 7-7 7" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg></span></summary><div class="qi-options">${entries.filter(x=>x[3]===g).map(x=>`<button type="button" data-qi-page="${x[0]}">${iconePainel(x[0])}<span>${x[1]}</span></button>`).join('')}</div></details>`).join('')}</nav><nav class="qi-trail" aria-label="Localização no painel"><button type="button" data-qi-page="inicio" aria-label="Início">${iconePainel("inicio")}</button><span>Você está em</span> <strong id="qi-location">Início</strong></nav>`;const before=nav||container.firstChild;container.insertBefore(s,before);const home=document.createElement('section');home.id='qi-inicio';home.className='qi-page';home.hidden=true;home.innerHTML=`<div class="qi-stats">${[['schools','Escolas cadastradas'],['questions','Questões carregadas no catálogo'],['reports','Relatórios no cache local']].map(([id,t])=>`<div class="qi-card qi-stat"><span class="qi-muted">${t}</span><b id="qi-stat-${id}">—</b><small class="qi-muted">Dados do seu painel</small></div>`).join('')}</div><div class="qi-grid">${[['ativacao','＋','Preparar avaliação','Selecione matérias, turmas e tempo.'],['monitoramento','◉','Acompanhar alunos','Veja o progresso e as autorizações.'],['relatorios','▥','Consultar resultados','Notas, documentos e exportações.'],['questoes','▤','Adicionar questões','Cadastro e importação com revisão.'],['banco-dados','⌕','Organizar biblioteca','Pesquisar e editar os conteúdos.'],['escolas','⌂','Gerenciar escolas','Cadastros e configurações por unidade.']].map(([id,i,t,d])=>`<button type="button" class="qi-card qi-shortcut" data-qi-page="${id}"><span class="qi-icon" aria-hidden="true">${iconePainel(id)}</span><h2>${t}</h2><span class="qi-muted">${d}</span></button>`).join('')}</div>`;container.insertBefore(home,nav?.nextSibling||null);$('#qi-function-search').addEventListener('input',e=>{const words=normalize(e.target.value).trim().split(/\s+/).filter(Boolean);$('#qi-search-results').innerHTML=words.length?entries.filter(x=>words.every(w=>normalize(x.join(' ')).includes(w))).map(x=>`<button type="button" class="qi-button" data-qi-page="${x[0]}">${x[1]} · ${x[2]}</button>`).join('')||'<p class="qi-muted">Nenhuma função encontrada.</p>':''});$('#qi-clear-search').onclick=()=>{$('#qi-function-search').value='';$('#qi-search-results').replaceChildren()};document.querySelectorAll('.qi-menus details').forEach(d=>d.addEventListener('toggle',()=>{if(d.open)document.querySelectorAll('.qi-menus details').forEach(other=>{if(other!==d)other.open=false})}));document.addEventListener('click',e=>{const b=e.target.closest('.btn-aba[data-aba]');if(!b)return;document.querySelectorAll('.qi-page').forEach(e=>e.hidden=true);setCurrent(b.dataset.aba.replace('aba-',''))});const demo=$('#demo-prof-overlay');if(demo)new MutationObserver(()=>document.body.classList.toggle('qi-demo-open',demo.classList.contains('ativo')||demo.getAttribute('aria-hidden')==='false')).observe(demo,{attributes:true,attributeFilter:['class','aria-hidden']});showSupport(false);}
function showSupport(open = true) {
 let section = $('#qi-suporte');
 if (!section) {
  section = document.createElement('section');
  section.id = 'qi-suporte';
  section.hidden = true;
  section.className = 'qi-page qi-card';
  section.innerHTML = `<h2 tabindex="-1">Backups e suporte</h2>
   <div id="qi-backup-slot"></div>
   <h3>Guia técnico</h3>
   <p>Guarde os arquivos de backup em uma pasta privada fora do repositório. Para restaurar relatórios, use o JSON gerado pelo Quiz. Para publicar uma avaliação, use o arquivo vinculado em Configurações do sistema.</p>
   <div class="qi-actions">
    <button type="button" class="qi-button" data-qi-page="identidade">Configurações do sistema</button>
    <button type="button" class="qi-button" id="qi-support-demo">Abrir demonstração do professor</button>
   </div>`;
  $('.container').append(section);
  $('#qi-support-demo').onclick = () => $('#btn-demo-prof')?.click();
  $('#qi-support-demo').hidden = !$('#btn-demo-prof');
 }
 const controls = $('#controles-cache-relatorios');
 if (controls) $('#qi-backup-slot').append(controls);
 if (!open) return;
 showCustom('suporte');
 section.querySelector('h2').focus();
 section.scrollIntoView({block:'start'});
}
function identityPanel(formMarkup) {
 let section = $('#qi-identidade');
 if (!section) {
  section = document.createElement('section');
  section.id = 'qi-identidade';
  section.className = 'qi-page qi-card qi-settings-panel';
  section.setAttribute('aria-labelledby', 'qi-settings-title');
  $('.container').append(section);
 }
 section.innerHTML = '<h2 id="qi-settings-title" tabindex="-1">Identidade visual e configurações</h2>' + formMarkup;
 showCustom('identidade');
 $('#qi-settings-title').focus();
 section.scrollIntoView({block:'start'});
 return section;
}
let conexaoIdentidade;
function conectarIdentidade() {
  if (!conexaoIdentidade) {
    conexaoIdentidade = Promise.all([
      import("https://www.gstatic.com/firebasejs/10.8.0/firebase-app.js"),
      import("https://www.gstatic.com/firebasejs/10.8.0/firebase-firestore.js")
    ]).then(([firebase, firestore]) => {
      const config = {
  apiKey: "AIzaSyCp40ALB_7lW7mOfX8NZkS8583YR3Khhbw",
  authDomain: "quiz-interativo-8a98c.firebaseapp.com",
  databaseURL: "https://quiz-interativo-8a98c-default-rtdb.firebaseio.com",
  projectId: "quiz-interativo-8a98c",
  storageBucket: "quiz-interativo-8a98c.firebasestorage.app",
  messagingSenderId: "948601017774",
  appId: "1:948601017774:web:bd0e038611ff6d2148643f"
};
      const app = firebase.initializeApp(config);
      return {app, firestore, ref: firestore.doc(firestore.getFirestore(app), "identidade_publica", "quiz")};
    }).catch(erro => { conexaoIdentidade = null; throw erro; });
  }
  return conexaoIdentidade;
}
function aplicarIdentidadePublicada(dados) {
  identity = validIdentity(dados);
  try { localStorage.setItem("quiz_identidade_v1", JSON.stringify(identity)); } catch {}
  paintIdentity();
}
async function carregarIdentidadePublicada() {
  try {
    const {firestore, ref} = await conectarIdentidade();
    const snapshot = await firestore.getDocFromServer(ref);
    if (snapshot.exists()) {
      aplicarIdentidadePublicada(snapshot.data());
      return;
    }
  } catch {}
  try {
    const resposta = await fetch("identidade-quiz.json", {cache:"no-store"});
    if (!resposta.ok) return;
    const dados = await resposta.json();
    if (Number(dados.atualizadoEm) >= identity.atualizadoEm) aplicarIdentidadePublicada(dados);
  } catch {}
}

async function showIdentity(){const d=identityPanel(`<form id="qi-identity-form"><div class="qi-form-grid"><label>Título<input name="titulo" maxlength="70" required value="${safe(identity.titulo)}"></label><label>Subtítulo<input name="subtitulo" maxlength="90" value="${safe(identity.subtitulo)}"></label><label>Cor de destaque<input name="cor" type="color" value="${identity.cor || '#c8fa64'}"></label><label>Endereço HTTPS da imagem de capa<input name="capa" type="url" pattern="https://.+" value="${safe(identity.capa)}" placeholder="https://..."></label><label>Marca de autoria / marca d’água<input name="marca" maxlength="60" value="${safe(identity.marca)}"></label><label>Logo (PNG, JPG ou WebP)<input type="file" name="logoFile" accept="image/png,image/jpeg,image/webp"></label><label>Ou endereço HTTPS do logo<input name="logoUrl" type="url" pattern="https://.+" value="${safe(httpsImage(identity.logo))}" placeholder="https://..."></label></div><figure class="qi-logo-preview" hidden><img alt="Prévia do logo" referrerpolicy="no-referrer"></figure><div class="qi-actions"><button type="button" class="qi-button" id="qi-remove-logo">Remover logo</button><button type="button" class="qi-button" id="qi-exportar-identidade">Exportar JSON</button><button type="button" class="qi-button" id="qi-importar-identidade">Importar JSON</button><button type="submit" class="qi-button primary">Salvar aparência</button></div><input id="qi-arquivo-identidade" type="file" accept=".json,application/json" hidden><p id="qi-identity-status" role="status" class="qi-muted"></p></form>`);
const publication = document.createElement('section');
publication.className = 'qi-note';
publication.innerHTML = `<h3>Publicação de avaliações</h3>
<p>Arquivo para vincular <strong><code>prova-publicada.json</code></strong></p>
<p>Abra a pasta principal do projeto <strong>quiz-interativo</strong>, selecione esse arquivo e permita a gravação no navegador.</p>
<button type="button" class="qi-button">Vincular ou trocar arquivo de publicação</button>
<p class="qi-muted" role="status"></p>`;
const form = d.querySelector('#qi-identity-form');
const identityHeading = document.createElement('h3');
identityHeading.textContent = 'Identidade visual';
d.querySelector('#qi-settings-title').textContent = 'Configurações do sistema';
form.before(publication, identityHeading);
publication.querySelector('button').onclick = async () => {
  const status = publication.querySelector('[role="status"]');
  if (typeof window.vincularArquivoPublicacao !== 'function') {
    status.textContent = 'O painel ainda está carregando. Tente novamente.';
    return;
  }
  const vinculado = await window.vincularArquivoPublicacao();
  status.textContent = vinculado
    ? 'Arquivo vinculado. Volte à Ativação de provas para continuar.'
    : 'O vínculo não foi atualizado.';
};
let draftLogo=identity.logo.startsWith('data:') ? identity.logo : '';
 const logoUrl = d.querySelector('[name="logoUrl"]');
 const preview = d.querySelector('.qi-logo-preview');
 const image = preview.querySelector('img');
 const currentLogo = () => httpsImage(logoUrl.value) || draftLogo;
 const refreshPreview = () => {
  const src = currentLogo();
  preview.hidden = !src;
  if (src) image.src = src;
  else image.removeAttribute('src');
 };
 image.onerror = () => { preview.hidden = true; };
 logoUrl.addEventListener('input', refreshPreview);
 refreshPreview();
d.querySelector('[name="logoFile"]').onchange=async e=>{const f=e.target.files[0];if(!f)return;if(f.size>3*1024*1024){feedback('Escolha uma imagem de até 3 MB.');e.target.value='';return}try{draftLogo=await smallLogo(f);logoUrl.value='';refreshPreview();$('#qi-identity-status').textContent='Logo preparado. Escolha como deseja salvar.'}catch{feedback('Não foi possível ler esta imagem.')}};$('#qi-remove-logo').onclick=()=>{draftLogo='';logoUrl.value='';d.querySelector('[name="logoFile"]').value='';refreshPreview();$('#qi-identity-status').textContent='O logo será removido ao salvar.'};
 const status = form.querySelector("#qi-identity-status");
 const arquivo = form.querySelector("#qi-arquivo-identidade");
 const ler = () => validIdentity({...Object.fromEntries(new FormData(form)), logo:currentLogo(), atualizadoEm:Date.now()});
 form.querySelector("#qi-exportar-identidade").onclick = () => {
   if (form.reportValidity()) download("identidade-quiz.json", JSON.stringify(ler(), null, 2), "application/json");
 };
 form.querySelector("#qi-importar-identidade").onclick = () => arquivo.click();
 arquivo.onchange = async () => {
   const selecionado = arquivo.files[0];
   arquivo.value = "";
   if (!selecionado) return;
   try {
     if (selecionado.size > 700000) throw new Error("O arquivo excede 700 KB.");
     const dados = JSON.parse(await selecionado.text());
     if (!dados || dados.versao !== 1 || typeof dados.titulo !== "string" || !dados.titulo.trim()) throw new Error("Selecione um JSON de identidade do Quiz.");
     const importada = validIdentity(dados);
     for (const campo of ["titulo", "subtitulo", "marca", "capa"]) form.elements[campo].value = importada[campo];
     form.elements.cor.value = importada.cor || "#c8fa64";
     logoUrl.value = httpsImage(importada.logo);
     draftLogo = importada.logo.startsWith("data:") ? importada.logo : "";
     form.elements.logoFile.value = "";
     refreshPreview();
     status.textContent = "Confira a prévia e clique em Salvar aparência para publicar.";
   } catch (erro) { status.textContent = erro.message; }
 };
 form.onsubmit = async evento => {
   evento.preventDefault();
   const botao = evento.submitter || form.querySelector('[type="submit"]');
   botao.disabled = true;
   status.textContent = "Publicando aparência…";
   try {
     const dados = ler();
     if (new Blob([JSON.stringify(dados)]).size > 700000) throw new Error("Escolha um logo menor.");
     const {app, firestore, ref} = await conectarIdentidade();
     const {getAuth} = await import("https://www.gstatic.com/firebasejs/10.8.0/firebase-auth.js");
     const auth = getAuth(app);
     await auth.authStateReady();
     if (!auth.currentUser || auth.currentUser.isAnonymous) throw new Error("Entre com uma conta de professor.");
     if (!navigator.onLine) throw new Error("Conecte-se à internet para publicar.");
     await firestore.setDoc(ref, dados);
     aplicarIdentidadePublicada(dados);
     status.textContent = "Aparência publicada. Atualize o Quiz nos outros dispositivos.";
   } catch (erro) {
     status.textContent = erro.code === "permission-denied" ? "O Firebase recusou a publicação. Confira a regra de identidade visual e o acesso de professor." : erro.message;
   } finally { botao.disabled = false; }
 };
}
function smallLogo(file){return new Promise((resolve,reject)=>{const img=new Image(),url=URL.createObjectURL(file);img.onload=()=>{const ratio=Math.min(1,192/img.width,192/img.height),c=document.createElement('canvas');c.width=Math.max(1,Math.round(img.width*ratio));c.height=Math.max(1,Math.round(img.height*ratio));c.getContext('2d').drawImage(img,0,0,c.width,c.height);URL.revokeObjectURL(url);resolve(c.toDataURL('image/png'))};img.onerror=()=>{URL.revokeObjectURL(url);reject(Error('Imagem inválida'))};img.src=url})}
function download(name,content,type='text/plain'){const url=URL.createObjectURL(new Blob([content],{type})),a=document.createElement('a');a.href=url;a.download=name;a.click();setTimeout(()=>URL.revokeObjectURL(url),1000)}
function preferences(){dialog('Preferências e acessibilidade',`<div class="qi-form-grid"><label>Tema<select id="qi-theme"><option value="dark">Escuro</option><option value="light">Claro</option></select></label><label>Cor de destaque<select id="qi-palette">${Object.entries(quizPalettes).map(([id, label]) => `<option value="${id}">${label}</option>`).join('')}</select></label><label>Tamanho do texto<select id="qi-scale"><option value="1">Padrão</option><option value="1.15">Ampliado</option><option value="1.3">Maior</option></select></label><label class="qi-switch"><input id="qi-contrast" type="checkbox"> Alto contraste</label><label class="qi-switch"><input id="qi-motion" type="checkbox"> Reduzir movimentos</label></div>`);$('#qi-palette').value=quizPalette;$('#qi-palette').onchange=e=>{
 quizPalette=e.target.value;
 try{localStorage.setItem('quiz_ui_paleta',quizPalette)}catch{}
 applyPreferences();
};$('#qi-theme').value=document.documentElement.dataset.qiTheme;$('#qi-scale').value=document.documentElement.style.getPropertyValue('--qi-scale')||'1';$('#qi-theme').onchange=e=>{try{localStorage.setItem('quiz_ui_tema',e.target.value)}catch{}applyPreferences()};$('#qi-scale').onchange=e=>{try{localStorage.setItem('quiz_ui_escala',e.target.value)}catch{}applyPreferences()};$('#qi-contrast').checked=document.documentElement.dataset.qiContrast==='true';$('#qi-motion').checked=document.documentElement.dataset.qiMotion==='true';$('#qi-contrast').onchange=e=>{try{localStorage.setItem('quiz_ui_contraste',e.target.checked?'1':'0')}catch{}applyPreferences()};$('#qi-motion').onchange=e=>{try{localStorage.setItem('quiz_ui_movimentos',e.target.checked?'1':'0')}catch{}applyPreferences()}}
const accessibilityIcon='<svg viewBox="0 0 24 24" width="26" height="26" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true" focusable="false"><circle cx="12" cy="4" r="2"/><path d="M3 8h18M12 7v7m0 0-5 7m5-7 5 7"/></svg>';
function closeAccount(focus=false){const menu=$('#qi-account-menu'),toggle=$('#qi-account-toggle');if(menu)menu.hidden=true;document.body.classList.remove('qi-account-open');if(toggle){toggle.setAttribute('aria-expanded','false');if(focus)toggle.focus()}}
function accountTools(head){
 const session=head.querySelector('.qi-session');if(!session)return;
 const wrapper=document.createElement('section');wrapper.className='qi-account';wrapper.setAttribute('aria-label','Conta do professor');
 wrapper.innerHTML=`<div class="qi-account-summary"><strong id="qi-account-name">Professor</strong><small>Professor autenticado</small></div><div class="qi-account-dropdown"><button type="button" class="qi-button" id="qi-account-toggle" aria-expanded="false" aria-controls="qi-account-menu">Minha conta <span class="qi-connection-dot" aria-hidden="true"></span><span aria-hidden="true">▾</span></button><div id="qi-account-menu" class="qi-account-menu" hidden><div class="qi-account-profile"><strong id="qi-menu-name"></strong><span id="qi-menu-session-email"></span><div class="qi-account-native"></div><small id="qi-menu-role"></small></div><section class="qi-connection-card" aria-label="Conexão do sistema"><strong>Conexão do sistema</strong><span id="qi-connection-state" role="status"></span><small id="qi-connection-sync"></small></section><nav aria-label="Opções da conta"><button type="button" class="qi-button qi-account-feature" data-qi-account-action="security"><strong>Minha conta e segurança</strong><small>Identificação e recuperação de senha</small></button><button type="button" class="qi-button qi-account-feature" data-qi-account-action="accessibility"><strong>Aparência e acessibilidade</strong><small>Tema, texto, contraste e movimentos</small></button><button type="button" class="qi-button qi-account-feature" data-qi-account-action="settings"><strong>Configurações do sistema</strong><small>Logo, título e marca de autoria</small></button><button type="button" class="qi-button qi-account-feature" data-qi-account-action="guide"><strong>Ajuda e guia de uso</strong><small>Demonstração guiada do painel</small></button></nav></div></div>`;
 session.before(wrapper);wrapper.querySelector('.qi-account-native').append(session);
 document.body.classList.add('qi-account-ready');
 const logout=session.querySelector('.btn-sair-professor');if(logout){logout.textContent='Sair da conta';logout.classList.add('qi-button');wrapper.querySelector('nav').append(logout)}
 const email = $('#professor-email-logado');
 if (email) email.style.setProperty('display', 'none', 'important');
 const sessionStatus = $('#status-conexao-professor');
 const update = () => {
  const address = email?.textContent.trim() || '';
  const profile = window.quizPerfilConta?.();
  const name = profile?.tipoConta ? profile.nome : address.includes('@') ? address.split('@')[0] : 'Professor';
  const offline = !navigator.onLine || document.body.classList.contains('modo-offline-professor');
  const role = offline ? 'Consulta local' : address.includes('@') ? 'Professor autenticado' : 'Professor';
  $('#qi-account-name').textContent = name;
  $('#qi-menu-name').textContent = name;
  $('#qi-menu-session-email').textContent = profile?.emailSessao || '';
  $('#qi-menu-role').textContent = role;
  wrapper.querySelector('.qi-account-summary small').textContent = role;
  wrapper.classList.toggle('qi-account-offline', offline);
  $('#qi-connection-state').textContent = offline ? 'Modo offline' : 'Navegador online';
  let lastSync = null;
  try { lastSync = localStorage.getItem('quiz_relatorios_cache_data_v10c3'); } catch {}
  const date = lastSync ? new Date(lastSync) : null;
  $('#qi-connection-sync').textContent = date && Number.isFinite(date.getTime())
   ? 'Última sincronização dos relatórios: ' + date.toLocaleString('pt-BR')
   : 'Sem sincronização de relatórios registrada neste navegador.';
 };
 const observer = new MutationObserver(update);
 for (const field of [email, sessionStatus]) {
  if (field) observer.observe(field, {childList:true, characterData:true, subtree:true});
 }
 observer.observe(document.body, {attributes:true, attributeFilter:['class']});
 window.addEventListener('online', update);
 window.addEventListener('offline', update);
 update();
 $('#qi-account-toggle').onclick = () => {
  const menu = $('#qi-account-menu');
  if (!menu.hidden) return closeAccount();
  update();
  menu.hidden = false;
  $('#qi-account-toggle').setAttribute('aria-expanded', 'true');
  document.body.classList.add('qi-account-open');
 };
 document.addEventListener('click',e=>{const action=e.target.closest('[data-qi-account-action]');if(action){closeAccount();if(action.dataset.qiAccountAction==='accessibility')preferences();if(action.dataset.qiAccountAction==='settings')showIdentity();if(action.dataset.qiAccountAction==='guide')$('#btn-demo-prof')?.click();if(action.dataset.qiAccountAction==='security')showAccount();return}if(!e.target.closest('.qi-account'))closeAccount()});
 document.addEventListener('keydown',e=>{if(e.key==='Escape'&&!$('#qi-account-menu').hidden){e.preventDefault();closeAccount(true)}});
}
function showAccount() {
 const profile = window.quizPerfilConta?.();
 let section = $('#qi-conta');
 if (!section) {
  section = document.createElement('section');
  section.id = 'qi-conta';
  section.className = 'qi-page qi-card qi-settings-panel';
  section.setAttribute('aria-labelledby', 'qi-account-title');
  $('.container').append(section);
 }
 section.innerHTML = '<h2 id="qi-account-title" tabindex="-1">Minha conta e segurança</h2>';
 if (profile) {
  const methods = [profile.senha ? 'E-mail e senha' : '', profile.google ? 'Google' : ''].filter(Boolean).join(', ');
  const fields = [
   ['Nome', profile.nome], ['Conectado como', profile.emailSessao || 'Não informado'],
   ...(profile.senha ? [['E-mail de recuperação de senha', profile.email]] : []),
   ...(profile.tipoConta ? [
    ['Identificação da sessão', 'Conta ativa'],
    ['Conta principal', 'Wagner Bizza · wagnerbizza@gmail.com'],
    ['Conta secundária', 'Wagner Santiago · wagnersantiago@prof.educacao.sp.gov.br'],
   ] : []),
   ['Perfil de acesso', 'Professor'], ['Confirmação do e-mail', profile.confirmado ? 'Confirmado' : 'Pendente'],
   ['Formas de entrada', methods || '—'],
  ];
  section.insertAdjacentHTML('beforeend', `<p class="qi-muted">Confira a conta que está usando nesta sessão.</p>
   <dl class="qi-account-fields">${fields.map(([label, value]) => `<div><dt>${label}</dt><dd>${safe(value)}</dd></div>`).join('')}</dl>
   <div class="qi-actions">${profile.senha ? '<button type="button" class="qi-button" id="qi-reset-password">Alterar minha senha</button>' : ''}
   <button type="button" class="qi-button" id="qi-account-sign-out">Sair desta conta</button></div>
   <p class="qi-muted" id="qi-password-status" role="status">${profile.senha ? 'O link para escolher uma nova senha será enviado para ' + safe(profile.email) + '.' : ''}</p>
   <section class="qi-account-google"><h3>Entrada com Google</h3>
   ${profile.google ? '<p><strong>Google vinculado</strong><br>' + safe(profile.googleEmail || 'E-mail não informado pelo Google') + '</p>'
    : profile.podeVincular ? '<p>Associe uma conta Google ao seu cadastro atual.</p><button type="button" class="qi-button" id="qi-link-google">Vincular Google</button><p id="qi-link-status" role="status"></p>'
    : '<p>Google não vinculado.</p>'}</section>`);
  $('#qi-account-sign-out').onclick = () => $('.qi-account .btn-sair-professor')?.click();
  const reset = $('#qi-reset-password');
  if (reset) reset.onclick = async () => {
   reset.disabled = true;
   try {
    await window.quizRecuperarSenhaAtual();
    $('#qi-password-status').textContent = 'Link enviado. Confira a caixa de entrada e o spam.';
   } catch {
    $('#qi-password-status').textContent = 'Não foi possível enviar o link. Tente novamente.';
   } finally { reset.disabled = false; }
  };
  const link = $('#qi-link-google');
  if (link) link.onclick = async () => {
   link.disabled = true;
   try {
    await window.quizVincularGoogle();
    showAccount();
   } catch (error) {
    $('#qi-link-status').textContent = error.code === 'auth/credential-already-in-use'
     ? 'Esse Google já está associado a outro cadastro no Quiz.'
     : 'O vínculo não foi concluído. Confira a conta selecionada e tente novamente.';
    link.disabled = false;
   }
  };
 } else {
  section.insertAdjacentHTML('beforeend', '<p>Entre no Quiz com uma conexão ativa para gerenciar a conta.</p>');
 }
 showCustom('conta');
 $('#qi-account-title').focus();
 section.scrollIntoView({block:'start'});
}
function init(){document.body.classList.add('qi-modern');if(location.pathname.endsWith('index.html')||location.pathname.endsWith('/')){document.body.classList.add('qi-student');const atraso=$('#codigo-entrada-atrasada-aluno'),recuperacao=$('#codigo-recuperacao-aluno');if(atraso)atraso.placeholder='Código de entrada atrasada';if(recuperacao)recuperacao.placeholder='Código de recuperação';}if(login)document.body.classList.add('qi-login');applyPreferences();const head=document.createElement('div');head.className='qi-header';head.innerHTML=`<a class="qi-brand" href="apresentacao.html"><span class="qi-logo"></span><span><b data-qi-title></b><small data-qi-subtitle></small></span></a><div class="qi-actions"><button type="button" class="qi-button" id="qi-preferences">◐ Preferências</button>${panel?'<a class="qi-button" href="index.html" target="_blank" rel="noopener">Área do aluno →</a>':login?'<a class="qi-button" href="apresentacao.html">Voltar à apresentação ↗</a>':'<a class="qi-button" href="login.html">Área do professor →</a>'}</div>`;document.body.prepend(head);if(panel){const session=$('.sessao-professor');if(session){session.classList.add('qi-session');head.querySelector('.qi-actions').prepend(session);const oldHeader=$('.container>header');if(oldHeader)oldHeader.hidden=true}const reload=$('#btn-recarregar-painel');if(reload){reload.textContent='↻ Recarregar';head.querySelector('.qi-actions').append(reload)}const bar=$('.barra-acoes-topo');if(bar)bar.hidden=true}const foot=document.createElement('footer');foot.className='qi-footer';foot.innerHTML='<span>Gestão de avaliações e aprendizagem</span><span class="qi-watermark" data-qi-mark></span>';document.body.append(foot);const pref=$('#qi-preferences');pref.innerHTML=accessibilityIcon+'<span>Preferências de leitura</span>';pref.classList.add('qi-preferences-entry');pref.onclick=preferences;const floating=document.createElement('button');floating.type='button';floating.className='qi-accessibility-float';floating.setAttribute('aria-label','Abrir opções de acessibilidade');floating.title='Acessibilidade';floating.innerHTML=accessibilityIcon;floating.onclick=preferences;document.body.append(floating);if(panel){accountTools(head);shell();enhanceQuestions()}document.addEventListener('click',e=>{const n=e.target.closest('[data-qi-page]');if(n){navigate(n.dataset.qiPage);if(panel)window.scrollTo(0,0);}if(e.target.closest('[data-qi-close]'))$('#qi-dialog').close()});document.querySelectorAll('label:not([for])').forEach((l,i)=>{if(l.querySelector('input,select,textarea'))return;const input=l.nextElementSibling;if(input&&/^(INPUT|SELECT|TEXTAREA)$/.test(input.tagName)){if(!input.id)input.id='qi-campo-'+i;l.htmlFor=input.id}});paintIdentity();carregarIdentidadePublicada();}
function enhanceQuestions(){const aba=$('#aba-questoes');if(!aba)return;aba.querySelector('h2').textContent='Biblioteca de questões';const form=$('#form-cadastrar-questao');if(form){const title=document.createElement('p');title.className='qi-note';title.textContent='Cadastre questões com cinco alternativas, de A a E. Confira o gabarito antes de salvar. Para várias questões, use a importação com revisão abaixo.';form.before(title)}const input=$('#input-arquivo-questoes');if(input)input.accept='.txt,.docx,.xlsx,.xls,.json';const tools=document.createElement('section');tools.className='qi-library-tools';tools.innerHTML=`<h3>Mais formas de adicionar questões</h3><p class="qi-muted">Importe um arquivo, cole conteúdo estruturado ou carregue uma fonte pública em JSON. Você revisa tudo antes de salvar.</p><div class="qi-actions"><button type="button" class="qi-button" id="qi-model">Baixar modelo JSON</button><button type="button" class="qi-button" id="qi-internet">Buscar conteúdo na internet</button><button type="button" class="qi-button" id="qi-url">Importar JSON por endereço</button></div><p class="qi-muted">Use conteúdos cuja utilização seja permitida e registre a fonte. Sites que não autorizam leitura pelo navegador precisam ser importados por arquivo.</p>`;const outrasImportacoes=$('#qi-outras-importacoes');if(outrasImportacoes)outrasImportacoes.append(tools);else form?.after(tools);$('#qi-model').onclick=()=>download('modelo-questoes-quiz.json',JSON.stringify({questoes:[{materia:'Programação Front-End',pergunta:'Qual linguagem estrutura uma página web?',opcoes:['HTML','CSS','SQL','Python','Java'],correta:'A',fonte:'Material do professor'}]},null,2),'application/json');$('#qi-internet').onclick=()=>{const materia=$('#cad-materia')?.value||'Ensino Médio';window.open('https://www.google.com/search?q='+encodeURIComponent(materia+' questões gabarito material educacional licença aberta'),'_blank','noopener,noreferrer')};$('#qi-url').onclick=()=>{dialog('Importar questões por endereço',`<form id="qi-url-form"><label>Endereço HTTPS de um arquivo JSON público<input type="url" id="qi-source-url" placeholder="https://…/questoes.json" required></label><p class="qi-note">A fonte precisa permitir leitura pelo navegador e fornecer pergunta, alternativas e gabarito. Não informe links com senhas ou tokens.</p><button class="qi-button primary" type="submit">Carregar para revisão</button><p id="qi-url-status" role="status"></p></form>`);$('#qi-url-form').onsubmit=async e=>{e.preventDefault();const url=new URL($('#qi-source-url').value);if(url.protocol!=='https:'||url.username||url.password){$('#qi-url-status').textContent='Informe um endereço HTTPS público.';return}const btn=e.submitter;btn.disabled=true;$('#qi-url-status').textContent='Carregando…';try{const controller=new AbortController(),timer=setTimeout(()=>controller.abort(),15000);let text;try{const r=await fetch(url.href,{signal:controller.signal,credentials:'omit',referrerPolicy:'no-referrer'});if(!r.ok)throw Error('A fonte respondeu HTTP '+r.status);text=await r.text()}finally{clearTimeout(timer)}if(text.length>2000000)throw Error('O arquivo excede 2 MB.');window.QuizBiblioteca.revisarTexto(text,$('#cad-materia')?.value,url.href)}catch(err){$('#qi-url-status').textContent='Não foi possível ler esta fonte. Baixe o JSON e use a importação por arquivo. '+err.message}finally{btn.disabled=false}}};}
window.QuizInterface={get identidade(){return {...identity}},dialog,safe,feedback,download,navigate,refreshOverview};if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',init);else init();
})();
