const $ = selector => document.querySelector(selector);
const dialog = $('dialog');
const form = $('form');
const campos = $('fieldset');
const salvar = $('button[type=submit]');
const descricao = form.elements.descricao;
function contar() {
  $('output').textContent = descricao.value.length + ' / 250';
}
descricao.oninput = contar;
function abrir(botao, linha) {
  const excluir = botao.matches('.excluir');
  form.action = botao.dataset.url || '/culturas';
  campos.disabled = campos.hidden = excluir;
  $('#aviso').hidden = !excluir;
  $('#aviso').textContent = excluir ? 'Excluir “' + linha.dataset.nome + '”? Esta ação não pode ser desfeita.' : '';
  $('#titulo').textContent = excluir ? 'Excluir cultura' : linha ? 'Editar cultura' : 'Nova cultura';
  form.elements.nome.value = linha?.dataset.nome || '';
  descricao.value = linha?.dataset.desc || '';
  contar();
  salvar.name = excluir ? 'confirmar' : '';
  salvar.value = 'sim';
  salvar.classList.toggle('perigo', excluir);
  salvar.textContent = excluir ? 'Confirmar exclusão' : linha ? 'Salvar alterações' : 'Cadastrar';
  dialog.showModal();
  if (!excluir) form.elements.nome.focus();
}
$('footer button').onclick = () => dialog.close();
if ($('#nova')) {
  $('#nova').onclick = e => abrir(e.currentTarget);
  const linhas = [...document.querySelectorAll('tbody tr')];
  for (const linha of linhas) {
    for (const b of linha.querySelectorAll('button')) b.onclick = () => abrir(b, linha);
  }
  const busca = $('input[type=search]');
  const normalizar = s => s.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase();
  function filtrar() {
    const filtro = normalizar(busca.value.trim());
    let n = 0;
    for (const linha of linhas) {
      linha.hidden = !normalizar(linha.dataset.nome).includes(filtro);
      if (!linha.hidden) n++;
    }
    $('#total').textContent = n + (n === 1 ? ' cultura' : ' culturas');
    $('#vazio').hidden = n > 0;
  }
  busca.oninput = filtrar;
  filtrar();
}
