const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch(); const ctx = await b.newContext({ acceptDownloads: true }); const p = await ctx.newPage();
  const errs = []; p.on('pageerror', e => errs.push(e.message));
  await p.goto('file://' + process.cwd() + '/full.html'); await p.waitForTimeout(400);
  await p.click('[data-step="7"]'); await p.waitForTimeout(150);
  const [d] = await Promise.all([p.waitForEvent('download', { timeout: 5000 }), p.click('[data-save-tpl="tpl-update"]')]);
  const path = await d.path(); console.log('download:', d.suggestedFilename(), require('fs').statSync(path).size, 'bytes');
  console.log('ERR', errs); await b.close();
})();
