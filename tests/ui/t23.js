const { chromium } = require('playwright'); const fs = require('fs');
(async () => {
  const b = await chromium.launch(); const ctx = await b.newContext({ viewport: { width: 1280, height: 900 } });
  await ctx.addInitScript(() => { window.__files = []; window.claude = { use: async () => ({ save: async ({ filename, data }) => { window.__files.push({ filename, text: typeof data === 'string' ? data : '' }); } }) }; });
  const p = await ctx.newPage(); const errs = []; p.on('pageerror', e => errs.push(e.message));
  await p.goto('file://' + process.cwd() + '/full.html'); await p.waitForTimeout(400);
  await p.click('[data-step="4"]'); await p.fill('#f-aa-displayName', 'Prairie Example Co.'); await p.press('#f-aa-displayName', 'Tab');
  await p.click('[data-step="3"]'); await p.fill('#f-queues-0-displayName', 'Sales Team'); await p.press('#f-queues-0-displayName', 'Tab');
  await p.click('[data-step="7"]'); await p.waitForTimeout(150);
  console.log('covers:', await p.$eval('[data-save-tpl="tpl-update"] + .muted', e => e.textContent));
  await p.click('[data-step="6"]'); await p.click('[data-tab="build"]'); fs.writeFileSync('run/Build-Names.ps1', await p.$eval('#code', e => e.textContent));
  await p.click('[data-tab="rollback"]'); fs.writeFileSync('run/Rollback-TeamsPhone.ps1', await p.$eval('#code', e => e.textContent));
  await p.click('[data-step="7"]'); await p.click('[data-save-tpl="tpl-update"]'); await p.waitForTimeout(300);
  const f = (await p.evaluate(() => window.__files)).pop(); fs.writeFileSync('runm/Update-TeamsPhone.ps1', f.text.replace(/^\uFEFF/, ''));
  console.log('ERR', errs); await b.close();
})();
