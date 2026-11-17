const { chromium } = require('playwright'); const fs = require('fs');
(async () => {
  const b = await chromium.launch(); const ctx = await b.newContext();
  await ctx.addInitScript(() => { window.__files = []; window.claude = { use: async () => ({ save: async ({ filename, data }) => { window.__files.push({ filename, text: typeof data === 'string' ? data : '' }); return true; } }) }; });
  const p = await ctx.newPage(); const errs = []; p.on('pageerror', e => errs.push(e.message));
  await p.goto('file://' + process.cwd() + '/full.html'); await p.waitForTimeout(400);
  await p.click('[data-step="7"]'); await p.waitForTimeout(150);
  for (const t of ['tpl-update', 'tpl-live']) { await p.click(`[data-save-tpl="${t}"]`); await p.waitForTimeout(250); }
  for (const [t, n] of [['tpl-discover', 'Discover-TeamsPhone.ps1'], ['tpl-build', 'Build-TeamsPhone.ps1']]) { await p.evaluate(([t, n]) => { const x = document.createElement('button'); x.dataset.saveTpl = t; x.dataset.saveName = n; x.id = 'tb-' + t; document.querySelector('main, body').appendChild(x); }, [t, n]); await p.click('#tb-' + t); await p.waitForTimeout(250); }
  const files = await p.evaluate(() => window.__files);
  files.forEach(f => fs.writeFileSync('runl/' + f.filename, f.text.replace(/^﻿/, '')));
  // an "older" update script with a different fingerprint and an older timestamp
  const old = files.find(f => f.filename === 'Update-TeamsPhone.ps1').text.replace(/^﻿/, '').replace(/fingerprint = '[^']+'/, "fingerprint = 'OLDOLD1'").replace(/generated = '[^']+'/, "generated = '2026-01-01T00:00:00.000Z'");
  fs.writeFileSync('runl/Update-Old.ps1', old);
  console.log(fs.readdirSync('runl'), 'ERR', errs); await b.close();
})();
