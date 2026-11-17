const { chromium } = require('playwright'); const fs = require('fs');
(async () => {
  const b = await chromium.launch(); const ctx = await b.newContext();
  await ctx.addInitScript(() => { window.__files = []; window.claude = { use: async () => ({ save: async ({ filename, data }) => { window.__files.push({ filename, text: typeof data === 'string' ? data : '' }); return true; } }) }; });
  const p = await ctx.newPage(); await p.goto('file://' + process.cwd() + '/full.html'); await p.waitForTimeout(400);
  for (const [t, n] of [['tpl-build', 'out_build.txt'], ['tpl-rollback', 'out_rollback.txt']]) { await p.evaluate(([t, n]) => { const x = document.createElement('button'); x.dataset.saveTpl = t; x.dataset.saveName = n; x.id = 'tb-' + t; document.body.appendChild(x); }, [t, n]); await p.click('#tb-' + t); await p.waitForTimeout(250); }
  (await p.evaluate(() => window.__files)).forEach(f => fs.writeFileSync(f.filename, f.text.replace(/^﻿/, '').replace(/\r\n/g, '\n')));
  await b.close();
})();
