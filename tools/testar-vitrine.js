// Roda a suíte da libr4 no site de testes, com as suítes divididas em páginas paralelas.
// Uso: PW=<node_modules/playwright-core> CHROME=<binário> node tools/testar-vitrine.js [url] [paginas=8] [suites,separadas]
const { chromium } = require(process.env.PW || 'playwright-core');
const url = process.argv[2] || 'https://qa-base-projetos.r4dev.com.br/vitrine/testes', n = +process.argv[3] || 8;
(async () => {
  const b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ['--no-sandbox'] });
  const p0 = await b.newPage(); await p0.goto(url + '?x=' + Date.now());
  // as lentas primeiro: cada suíte é um trabalho e as páginas vão pegando da fila
  const suites = await p0.evaluate(() => R4Test.suites.map(s => ({ nome: s.name, lenta: !!s.slow })));
  await p0.close();
  const so = process.argv[4] ? process.argv[4].split(',') : null;
  const fila = suites.filter(s => !so || so.includes(s.nome)).sort((x, y) => y.lenta - x.lenta)
    .flatMap(s => s.nome === 'vitrine' ? Array.from({ length: n }, (_, i) => ({ nome: s.nome, parte: (i + 1) + '/' + n })) : [s]), rs = [];
  await Promise.all(Array.from({ length: n }, async () => {
    for (let job; (job = fila.shift());) {
      const nome = job.nome;
      const c = await b.newContext(), q = await c.newPage();
      await q.goto(url + '?auto=1&suite=' + nome + (job.parte ? '&parte=' + job.parte : '') + '&x=' + Date.now());
      await q.waitForFunction(() => window.__R4_TESTS && window.__R4_TESTS.done, null, { timeout: 280000 });
      rs.push(Object.assign({ nome }, await q.evaluate(() => { const { passed, failed, skipped, ms, failures } = window.__R4_TESTS; return { passed, failed, skipped, ms, failures }; })));
      await c.close();
    }
  }));
  const soma = k => rs.reduce((a, r) => a + r[k], 0);
  console.log('passou', soma('passed'), 'falhou', soma('failed'), 'pulou', soma('skipped'), 'tempo', rs.sort((x, y) => y.ms - x.ms).slice(0, 4).map(r => r.nome + ' ' + Math.round(r.ms / 1000) + 's').join(', '));
  rs.flatMap(r => r.failures).forEach(f => console.log('FALHA', f.suite, '|', f.name, '|', f.error));
  await b.close(); process.exit(soma('failed') ? 1 : 0);
})().catch(e => { console.error(e.message); process.exit(2); });
