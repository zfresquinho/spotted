// Testa todas as rotas da API Spotted e guarda cada resposta em postman/respostas/.
// Uso: node postman/testar-rotas.mjs [url da API]
//   por omissão usa a API online: https://spotted-htb7.onrender.com/api
//
// Cria um utilizador de teste novo e, no fim, apaga-o com a rota DELETE /auth/conta.
// Os check-ins, avaliações e consumos dele são apagados em cascata (ON DELETE CASCADE).

import { mkdir, rm, writeFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const BASE = process.argv[2] ?? "https://spotted-htb7.onrender.com/api";
const PASTA = dirname(fileURLToPath(import.meta.url));
const RESPOSTAS = join(PASTA, "respostas");

const carimbo = Date.now();
const teste = {
  nome: "Utilizador de Teste",
  email: `teste.${carimbo}@exemplo.pt`,
  password: "Spotted2026!",
};
const emailNovo = `teste.${carimbo}.novo@exemplo.pt`;

// Valores que os testes vão apanhando das respostas anteriores
const v = { token: null, idCheckinQr: null, idBebidaSpot: null };

// Spot 1 (Lux Frágil): código QR e carta (Caneca, Gin tónico, Shot de tequila, Água)
// Spot 2 (Musicbox): coordenadas para o check-in por GPS
const QR_SPOT_1 = "7c1e4b2a-0001-4a1b-9c00-000000000001";
const MUSICBOX = { latitude: 38.707167, longitude: -9.143434 };

// Cada teste: nome do ficheiro, descrição, pedido e código HTTP esperado.
// "depois" corre com o corpo da resposta, para guardar valores para os testes seguintes.
const testes = [
  // ---------- Estado e dados públicos ----------
  { pasta: "01-publico", nome: "health", desc: "Estado do servidor e da BD", metodo: "GET", url: "/health", esperado: 200 },
  { pasta: "01-publico", nome: "listar-spots", desc: "Lista os 31 spots (com pessoasAgora, RF18)", metodo: "GET", url: "/spots", esperado: 200 },
  { pasta: "01-publico", nome: "listar-spots-zona-2", desc: "Filtra os spots pela zona 2 (Cais do Sodré)", metodo: "GET", url: "/spots?zona=2", esperado: 200 },
  { pasta: "01-publico", nome: "ficha-spot-1", desc: "Ficha completa do spot 1 (médias por critério e bebidas avaliadas)", metodo: "GET", url: "/spots/1", esperado: 200 },
  { pasta: "01-publico", nome: "ficha-spot-inexistente", desc: "Spot que não existe", metodo: "GET", url: "/spots/9999", esperado: 404 },
  { pasta: "01-publico", nome: "listar-bebidas", desc: "Catálogo de bebidas", metodo: "GET", url: "/bebidas", esperado: 200 },
  { pasta: "01-publico", nome: "rota-inexistente", desc: "Rota que não existe", metodo: "GET", url: "/nao-existe", esperado: 404 },

  // ---------- Registo e login ----------
  { pasta: "02-auth", nome: "registar", desc: "Cria o utilizador de teste", metodo: "POST", url: "/auth/registar", corpo: { ...teste, data_nascimento: "2000-05-10", aceitou_rgpd: true }, esperado: 201 },
  { pasta: "02-auth", nome: "registar-email-repetido", desc: "Mesmo email outra vez", metodo: "POST", url: "/auth/registar", corpo: { ...teste, data_nascimento: "2000-05-10", aceitou_rgpd: true }, esperado: 400 },
  { pasta: "02-auth", nome: "registar-menor-18", desc: "Data de nascimento com menos de 18 anos", metodo: "POST", url: "/auth/registar", corpo: { ...teste, email: `menor.${carimbo}@exemplo.pt`, data_nascimento: "2015-01-01", aceitou_rgpd: true }, esperado: 400 },
  { pasta: "02-auth", nome: "registar-sem-rgpd", desc: "Sem aceitar os termos de privacidade", metodo: "POST", url: "/auth/registar", corpo: { ...teste, email: `rgpd.${carimbo}@exemplo.pt`, data_nascimento: "2000-05-10", aceitou_rgpd: false }, esperado: 400 },
  { pasta: "02-auth", nome: "registar-password-curta", desc: "Palavra-passe com menos de 8 caracteres", metodo: "POST", url: "/auth/registar", corpo: { ...teste, email: `curta.${carimbo}@exemplo.pt`, password: "123", data_nascimento: "2000-05-10", aceitou_rgpd: true }, esperado: 400 },
  { pasta: "02-auth", nome: "login-password-errada", desc: "Login com a palavra-passe errada", metodo: "POST", url: "/auth/login", corpo: { email: teste.email, password: "errada123" }, esperado: 401 },
  { pasta: "02-auth", nome: "login", desc: "Login do utilizador de teste (devolve o token JWT)", metodo: "POST", url: "/auth/login", corpo: { email: teste.email, password: teste.password }, esperado: 200, depois: (r) => { v.token = r.token; } },

  // ---------- Perfil ----------
  { pasta: "03-perfil", nome: "perfil-sem-token", desc: "Perfil sem token", metodo: "GET", url: "/auth/perfil", semToken: true, esperado: 401 },
  { pasta: "03-perfil", nome: "perfil", desc: "Perfil do utilizador autenticado", metodo: "GET", url: "/auth/perfil", esperado: 200 },
  { pasta: "03-perfil", nome: "peso", desc: "Guarda o peso (70 kg)", metodo: "PUT", url: "/auth/peso", corpo: { pesoKg: 70 }, esperado: 200 },
  { pasta: "03-perfil", nome: "peso-invalido", desc: "Peso fora do intervalo 30–300 kg", metodo: "PUT", url: "/auth/peso", corpo: { pesoKg: 10 }, esperado: 400 },
  { pasta: "03-perfil", nome: "sexo", desc: "Guarda o sexo (F)", metodo: "PUT", url: "/auth/sexo", corpo: { sexo: "F" }, esperado: 200 },
  { pasta: "03-perfil", nome: "email", desc: "Muda o email para um novo", metodo: "PUT", url: "/auth/email", corpo: { email: emailNovo }, esperado: 200 },
  { pasta: "03-perfil", nome: "email-de-outro-utilizador", desc: "Email que já pertence a outra conta", metodo: "PUT", url: "/auth/email", corpo: { email: "beatriz@exemplo.pt" }, esperado: 400 },
  { pasta: "03-perfil", nome: "perfil-depois-das-alteracoes", desc: "Perfil já com peso, sexo e email novos", metodo: "GET", url: "/auth/perfil", esperado: 200 },

  // ---------- Check-in ----------
  { pasta: "04-checkin", nome: "checkin-sem-token", desc: "Check-in sem token", metodo: "POST", url: "/checkins/qr", corpo: { codigoQR: QR_SPOT_1 }, semToken: true, esperado: 401 },
  { pasta: "04-checkin", nome: "checkin-qr-formato-invalido", desc: "Código QR que não é um UUID", metodo: "POST", url: "/checkins/qr", corpo: { codigoQR: "codigo-falso" }, esperado: 400 },
  { pasta: "04-checkin", nome: "checkin-qr-desconhecido", desc: "Código QR com formato válido mas de nenhum spot", metodo: "POST", url: "/checkins/qr", corpo: { codigoQR: "7c1e4b2a-9999-4a1b-9c00-000000009999" }, esperado: 404 },
  { pasta: "04-checkin", nome: "checkin-qr", desc: "Check-in por QR no spot 1 (Lux Frágil)", metodo: "POST", url: "/checkins/qr", corpo: { codigoQR: QR_SPOT_1 }, esperado: 201, depois: (r) => { v.idCheckinQr = r.id ?? r.idCheckin ?? r.checkin?.id; } },
  { pasta: "04-checkin", nome: "checkin-qr-repetido", desc: "Segundo check-in no mesmo spot (devolve o que já está ativo)", metodo: "POST", url: "/checkins/qr", corpo: { codigoQR: QR_SPOT_1 }, esperado: 200 },
  { pasta: "04-checkin", nome: "checkin-gps-longe", desc: "Check-in por GPS no spot 2 estando no IADE (longe)", metodo: "POST", url: "/checkins/gps", corpo: { idSpot: 2, latitude: 38.7681, longitude: -9.0947, accuracy: 10 }, esperado: 403 },
  { pasta: "04-checkin", nome: "checkin-gps-pouco-preciso", desc: "Check-in por GPS com precisão de 500 m", metodo: "POST", url: "/checkins/gps", corpo: { idSpot: 2, ...MUSICBOX, accuracy: 500 }, esperado: 422 },
  { pasta: "04-checkin", nome: "checkin-gps", desc: "Check-in por GPS no spot 2 (Musicbox), à porta", metodo: "POST", url: "/checkins/gps", corpo: { idSpot: 2, ...MUSICBOX, accuracy: 10 }, esperado: 201 },
  { pasta: "04-checkin", nome: "checkins-ativos", desc: "Check-ins ativos (os dois de cima)", metodo: "GET", url: "/checkins/ativos", esperado: 200 },

  // ---------- Avaliar o spot (RF06/RF07) ----------
  { pasta: "05-avaliar-spot", nome: "avaliar-spot-notas-invalidas", desc: "Notas fora de 1–5", metodo: "POST", url: "/spots/1/avaliacoes", corpo: { ambiente: 7, musica: 4, preco: 3, servico: 4 }, esperado: 400 },
  { pasta: "05-avaliar-spot", nome: "avaliar-spot-sem-checkin", desc: "Avaliar o spot 3, onde não há check-in", metodo: "POST", url: "/spots/3/avaliacoes", corpo: { ambiente: 4, musica: 4, preco: 3, servico: 4 }, esperado: 403 },
  { pasta: "05-avaliar-spot", nome: "avaliar-spot", desc: "Avalia o spot 1 com check-in ativo", metodo: "POST", url: "/spots/1/avaliacoes", corpo: { ambiente: 5, musica: 4, preco: 3, servico: 4, comentario: "Teste automático da API." }, esperado: 201 },
  { pasta: "05-avaliar-spot", nome: "avaliar-spot-repetido", desc: "Segunda avaliação na mesma visita", metodo: "POST", url: "/spots/1/avaliacoes", corpo: { ambiente: 5, musica: 5, preco: 5, servico: 5 }, esperado: 409 },

  // ---------- A minha noite e avaliar bebida (RF09–RF11, RF15) ----------
  { pasta: "06-noite", nome: "noite-atual-vazia", desc: "Noite atual antes de registar bebidas", metodo: "GET", url: "/noites/atual", esperado: 200 },
  { pasta: "06-noite", nome: "consumo-bebida-inexistente", desc: "Regista uma bebida que não existe", metodo: "POST", url: "/noites/atual/consumos", corpo: { idBebida: 9999 }, esperado: 404 },
  { pasta: "06-noite", nome: "consumo-na-carta", desc: "Regista um Gin tónico, que está na carta do spot 1 (traz o campo avaliar)", metodo: "POST", url: "/noites/atual/consumos", corpo: { idBebida: 5 }, esperado: 201, depois: (r) => { v.idBebidaSpot = r.avaliar?.idBebidaSpot; v.idCheckinAvaliar = r.avaliar?.idCheckin; } },
  { pasta: "06-noite", nome: "consumo-fora-da-carta", desc: "Regista um Mojito, que não está na carta de nenhum check-in ativo (avaliar a null)", metodo: "POST", url: "/noites/atual/consumos", corpo: { idBebida: 4 }, esperado: 201 },
  { pasta: "06-noite", nome: "noite-atual", desc: "Noite atual com os dois consumos", metodo: "GET", url: "/noites/atual", esperado: 200 },
  { pasta: "06-noite", nome: "historico-noites", desc: "Histórico de noites (RF16)", metodo: "GET", url: "/noites", esperado: 200 },
  { pasta: "06-noite", nome: "avaliar-bebida-nota-invalida", desc: "Nota 9 na avaliação da bebida", metodo: "POST", url: () => `/checkins/${v.idCheckinAvaliar}/avaliacoes-bebida`, corpo: () => ({ idBebidaSpot: v.idBebidaSpot, nota: 9 }), esperado: 400 },
  { pasta: "06-noite", nome: "avaliar-bebida-fora-da-carta", desc: "Bebida da carta de um spot sem check-in (idBebidaSpot 8 = Mojito da Pensão, spot 3)", metodo: "POST", url: () => `/checkins/${v.idCheckinAvaliar}/avaliacoes-bebida`, corpo: { idBebidaSpot: 8, nota: 4 }, esperado: 403 },
  { pasta: "06-noite", nome: "avaliar-bebida", desc: "Avalia o Gin tónico do spot 1 (RF15)", metodo: "POST", url: () => `/checkins/${v.idCheckinAvaliar}/avaliacoes-bebida`, corpo: () => ({ idBebidaSpot: v.idBebidaSpot, nota: 5, comentario: "Teste automático da API." }), esperado: 201 },
  { pasta: "06-noite", nome: "avaliar-bebida-repetida", desc: "Segunda avaliação da mesma bebida na mesma visita", metodo: "POST", url: () => `/checkins/${v.idCheckinAvaliar}/avaliacoes-bebida`, corpo: () => ({ idBebidaSpot: v.idBebidaSpot, nota: 3 }), esperado: 409 },

  // ---------- Checkout e histórico ----------
  { pasta: "07-checkout", nome: "checkout", desc: "Termina o check-in do spot 1", metodo: "POST", url: () => `/checkins/${v.idCheckinQr}/checkout`, esperado: 200 },
  { pasta: "07-checkout", nome: "checkout-repetido", desc: "Checkout de um check-in que já terminou", metodo: "POST", url: () => `/checkins/${v.idCheckinQr}/checkout`, esperado: 404 },
  { pasta: "07-checkout", nome: "spots-visitados", desc: "Spots visitados (RF16)", metodo: "GET", url: "/checkins/spots", esperado: 200 },

  // ---------- RGPD ----------
  { pasta: "08-rgpd", nome: "exportar-dados", desc: "Exporta todos os dados do utilizador (RGPD)", metodo: "GET", url: "/auth/exportar", esperado: 200 },
  { pasta: "08-rgpd", nome: "eliminar-conta", desc: "Elimina a conta de teste (apaga tudo em cascata)", metodo: "DELETE", url: "/auth/conta", esperado: 200 },
  { pasta: "08-rgpd", nome: "login-depois-de-eliminar", desc: "Login com a conta já eliminada", metodo: "POST", url: "/auth/login", corpo: () => ({ email: emailNovo, password: teste.password }), esperado: 401 },
];

const valor = (x) => (typeof x === "function" ? x() : x);

// O token nunca é guardado nos ficheiros
function semSegredos(obj) {
  return JSON.parse(JSON.stringify(obj ?? null, (k, val) => (k === "token" ? "<token JWT omitido>" : val)));
}

async function correr(t, n) {
  const url = valor(t.url);
  const corpo = valor(t.corpo);
  const headers = { "Content-Type": "application/json" };
  if (v.token && !t.semToken) headers.Authorization = `Bearer ${v.token}`;

  const inicio = performance.now();
  const res = await fetch(BASE + url, { method: t.metodo, headers, body: corpo ? JSON.stringify(corpo) : undefined });
  const ms = Math.round(performance.now() - inicio);
  const texto = await res.text();
  let resposta;
  try { resposta = JSON.parse(texto); } catch { resposta = texto; }

  const ok = res.status === t.esperado;
  if (ok && t.depois) t.depois(resposta);

  const ficheiro = `${String(n).padStart(2, "0")}-${t.nome}.json`;
  await mkdir(join(RESPOSTAS, t.pasta), { recursive: true });
  await writeFile(join(RESPOSTAS, t.pasta, ficheiro), JSON.stringify({
    teste: t.desc,
    pedido: { metodo: t.metodo, url: BASE + url, autenticado: Boolean(headers.Authorization), corpo: corpo ?? null },
    esperado: t.esperado,
    resposta: { status: res.status, tempoMs: ms, corpo: semSegredos(resposta) },
    resultado: ok ? "OK" : "FALHOU",
  }, null, 2) + "\n");

  console.log(`${ok ? "✅" : "❌"} ${String(n).padStart(2)} ${t.metodo.padEnd(6)} ${url.padEnd(40)} ${res.status} (esperado ${t.esperado}) ${ms} ms`);
  return { n, t, url, status: res.status, ms, ok, ficheiro: `respostas/${t.pasta}/${ficheiro}` };
}

// Coleção Postman (v2.1) com os mesmos pedidos, para importar e correr no Postman
function colecao() {
  const pastas = new Map();
  for (const t of testes) {
    const url = valor(t.url)
      .replace(/\/checkins\/(undefined|null|\d+)\/avaliacoes/, "/checkins/{{idCheckin}}/avaliacoes")
      .replace(/\/checkins\/(undefined|null|\d+)\/checkout/, "/checkins/{{idCheckin}}/checkout");
    let corpo = valor(t.corpo);
    if (corpo?.idBebidaSpot && corpo.idBebidaSpot !== 8) corpo = { ...corpo, idBebidaSpot: "{{idBebidaSpot}}" };
    const corpoTexto = corpo ? JSON.stringify(corpo, null, 2).replace('"{{idBebidaSpot}}"', "{{idBebidaSpot}}") : null;
    const guardar = [];
    if (t.nome === "login") guardar.push('pm.collectionVariables.set("token", pm.response.json().token);');
    if (t.nome === "checkin-qr") guardar.push('pm.collectionVariables.set("idCheckin", pm.response.json().idCheckin);');
    if (t.nome === "consumo-na-carta") guardar.push('const a = pm.response.json().avaliar; if (a) pm.collectionVariables.set("idBebidaSpot", a.idBebidaSpot);');
    const item = {
      name: `${t.nome} — ${t.desc}`,
      request: {
        method: t.metodo,
        header: [{ key: "Content-Type", value: "application/json" }],
        url: { raw: `{{baseUrl}}${url}` },
        ...(t.semToken || ["01-publico", "02-auth"].includes(t.pasta) ? { auth: { type: "noauth" } } : {}),
        ...(corpoTexto ? { body: { mode: "raw", raw: corpoTexto } } : {}),
      },
      event: [{ listen: "test", script: { exec: [
        `pm.test("Código ${t.esperado}", () => pm.response.to.have.status(${t.esperado}));`,
        ...guardar,
      ] } }],
    };
    if (!pastas.has(t.pasta)) pastas.set(t.pasta, []);
    pastas.get(t.pasta).push(item);
  }
  return {
    info: { name: "Spotted API", description: "Todas as rotas da API Spotted. Correr pela ordem: o login guarda o token e o check-in guarda o idCheckin. Mudar o email do registo antes de cada execução.", schema: "https://schema.getpostman.com/json/collection/v2.1.0/collection.json" },
    auth: { type: "bearer", bearer: [{ key: "token", value: "{{token}}", type: "string" }] },
    variable: [
      { key: "baseUrl", value: "https://spotted-htb7.onrender.com/api" },
      { key: "token", value: "" },
      { key: "idCheckin", value: "" },
      { key: "idBebidaSpot", value: "" },
    ],
    item: [...pastas].map(([name, item]) => ({ name, item })),
  };
}

async function main() {
  console.log(`API: ${BASE}\nUtilizador de teste: ${teste.email}\n`);
  await rm(RESPOSTAS, { recursive: true, force: true });

  const resultados = [];
  for (const [i, t] of testes.entries()) {
    try {
      resultados.push(await correr(t, i + 1));
    } catch (e) {
      console.log(`❌ ${i + 1} ${t.nome}: ${e.message}`);
      resultados.push({ n: i + 1, t, url: valor(t.url), status: "erro", ms: 0, ok: false, ficheiro: "—" });
    }
  }

  const ok = resultados.filter((r) => r.ok).length;
  const data = new Date().toLocaleString("pt-PT", { timeZone: "Europe/Lisbon" });
  const linhas = resultados.map((r) =>
    `| ${r.n} | ${r.ok ? "✅" : "❌"} | \`${r.t.metodo}\` | \`${r.url}\` | ${r.t.desc} | ${r.t.esperado} | ${r.status} | ${r.ms} | [ver](${r.ficheiro}) |`);

  await writeFile(join(PASTA, "RESULTADOS.md"), `# Testes da API Spotted

Executado a ${data} contra \`${BASE}\`, com o script [\`testar-rotas.mjs\`](testar-rotas.mjs).

**Resultado: ${ok} de ${resultados.length} testes com o código esperado.**

O script cria um utilizador de teste, usa-o em todas as rotas e apaga-o no fim com \`DELETE /auth/conta\`. Os check-ins, avaliações e consumos dele são apagados em cascata, por isso a BD fica como estava. O token JWT nunca é guardado nos ficheiros.

Cada resposta completa (pedido, código, tempo e corpo) está em [\`respostas/\`](respostas/), numa pasta por tema e num ficheiro com o nome do teste.

| # | | Método | Rota | Teste | Esperado | Recebido | ms | Resposta |
|---|---|---|---|---|---|---|---|---|
${linhas.join("\n")}

## Como repetir

\`\`\`bash
node postman/testar-rotas.mjs                              # API online (Render)
node postman/testar-rotas.mjs http://localhost:3000/api    # servidor local
\`\`\`

Para usar no Postman: importar [\`Spotted.postman_collection.json\`](Spotted.postman_collection.json) e um dos environments ([\`Spotted.postman_environment.json\`](Spotted.postman_environment.json) para o Render ou [\`Spotted-local.postman_environment.json\`](Spotted-local.postman_environment.json) para o servidor local), e correr a coleção pela ordem (Run collection). O login guarda o token e o check-in guarda o \`idCheckin\` nas variáveis da coleção. Antes de cada execução, mudar o email nos pedidos de registo e login, porque o email não pode repetir.
`);

  await writeFile(join(PASTA, "Spotted.postman_collection.json"), JSON.stringify(colecao(), null, 2) + "\n");
  console.log(`\n${ok}/${resultados.length} OK. Resultados em postman/RESULTADOS.md`);
  process.exitCode = ok === resultados.length ? 0 : 1;
}

main();
