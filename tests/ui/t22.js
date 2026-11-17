const { chromium } = require('playwright'); const fs = require('fs');
(async () => {
  const b = await chromium.launch(); const ctx = await b.newContext({ viewport: { width: 1280, height: 900 } });
  await ctx.addInitScript(() => { window.__files = []; window.claude = { use: async () => ({ save: async ({ filename, data }) => { window.__files.push({ filename, text: typeof data === 'string' ? data : '' }); } }) }; });
  const p = await ctx.newPage(); const errs = []; p.on('pageerror', e => errs.push('PAGEERR ' + e.message));
  await p.goto('file://' + process.cwd() + '/full.html'); await p.waitForTimeout(400);
  await p.click('[data-step="7"]'); await p.waitForTimeout(200);
  await p.check('[data-editor="priya.shah@example.ca"]'); await p.waitForTimeout(150);
  await p.fill('#f-manage-closedMessage', 'Closed for a snow day.'); await p.press('#f-manage-closedMessage', 'Tab'); await p.waitForTimeout(150);
  console.log((await p.$$eval('.cmd code', cs => cs.map(c => c.textContent))).join('\n'));
  await p.click('[data-save-tpl="tpl-update"]'); await p.waitForTimeout(300);
  const f = (await p.evaluate(() => window.__files))[0]; fs.writeFileSync('runm/Update-TeamsPhone.ps1', f.text.replace(/^﻿/, '')); console.log('saved', f.filename, f.text.length);
  await p.screenshot({ path: 'manage.png', fullPage: true });
  await p.setViewportSize({ width: 390, height: 800 }); await p.waitForTimeout(100); console.log('sw390', await p.evaluate(() => document.documentElement.scrollWidth));
  console.log('ERR', errs); await b.close();
})();
