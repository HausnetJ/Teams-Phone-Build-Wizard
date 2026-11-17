const { chromium } = require('playwright'); const fs = require('fs');
(async () => {
  const b = await chromium.launch(); const ctx = await b.newContext({ viewport: { width: 1280, height: 900 } });
  await ctx.addInitScript(() => { window.__files = []; window.claude = { use: async () => ({ save: async ({ filename, data }) => { window.__files.push({ filename, text: typeof data === 'string' ? data : '' }); } }) }; });
  const p = await ctx.newPage(); const errs = []; p.on('pageerror', e => errs.push(e.message));
  await p.goto('file://' + process.cwd() + '/full.html'); await p.waitForTimeout(400);
  await p.click('[data-step="4"]'); await p.click('[data-add="aa.options"]'); await p.waitForTimeout(100);
  const n = await p.$$eval('[data-bind$=".key"][data-bind^="aa.options"]', e => e.length) - 1;
  await p.selectOption(`[data-bind="aa.options.${n}.key"]`, '3');
  await p.fill(`[data-bind="aa.options.${n}.label"]`, 'Leave a message'); await p.press(`[data-bind="aa.options.${n}.label"]`, 'Tab');
  await p.selectOption(`[data-bind="aa.options.${n}.targetType"]`, 'Voicemail'); await p.waitForTimeout(150);
  await p.fill(`[data-bind="aa.options.${n}.target"]`, 'sales@example.ca'); await p.press(`[data-bind="aa.options.${n}.target"]`, 'Tab');
  await p.click('#btn-prompt'); await p.waitForTimeout(100);
  console.log('prompt:', await p.inputValue('#f-aa-menuPrompt'));
  await p.click('[data-step="7"]'); await p.click('[data-save-tpl="tpl-update"]'); await p.waitForTimeout(300);
  const f = (await p.evaluate(() => window.__files)).pop(); fs.writeFileSync('runm/Update-TeamsPhone.ps1', f.text.replace(/^\uFEFF/, ''));
  console.log('ERR', errs); await b.close();
})();
