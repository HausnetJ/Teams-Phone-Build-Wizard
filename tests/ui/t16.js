const { chromium } = require('playwright'); const fs = require('fs');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1280, height: 900 } });
  const errs = []; p.on('pageerror', e => errs.push('PAGEERR ' + e.message));
  await p.goto('file://' + process.cwd() + '/full.html'); await p.waitForTimeout(500);
  console.log('org', await p.inputValue('#f-tenant-orgName'));
  await p.click('[data-step="5"]'); await p.waitForTimeout(150);
  await p.check('#f-pilot-enabled'); await p.waitForTimeout(150);
  await p.uncheck('[data-pilot-user="jordan.lee@example.ca"]'); await p.waitForTimeout(150);
  await p.fill('#f-pilot-trialEnds', '2026-12-05'); await p.press('#f-pilot-trialEnds', 'Tab'); await p.waitForTimeout(150);
  console.log(await p.$eval('fieldset', f => f.innerText.slice(0, 700)));
  await p.screenshot({ path: 'pilot-num.png', fullPage: true });
  await p.click('[data-step="6"]'); await p.waitForTimeout(200);
  console.log(await p.$eval('details[data-sec="pilot"]', d => d.innerText.slice(0, 1500)));
  const sel = await p.$$('details[data-sec="pilot"] select'); await sel[0].selectOption('pass'); await p.waitForTimeout(150);
  const sel2 = await p.$$('details[data-sec="pilot"] select'); await sel2[1].selectOption('fail'); await p.waitForTimeout(150);
  console.log('score:', await p.$eval('details[data-sec="pilot"] .sec-body p', e => e.innerText));
  fs.mkdirSync('runp', { recursive: true });
  for (const [tab, f] of [['build','Build-TeamsPhone.ps1'],['rollback','Rollback-TeamsPhone.ps1'],['pilot','Get-PilotNumbers.ps1'],['swap','Switch-ToPortedNumbers.ps1'],['checklist','CHECKLIST.md']]) {
    await p.click(`[data-tab="${tab}"]`); await p.waitForTimeout(100); fs.writeFileSync('runp/' + f, await p.$eval('#code', e => e.textContent)); }
  console.log('risks:', (await p.$eval('details[data-sec="risk"]', d => d.innerText)).split('\n').filter(l => /pilot|trial|Pilot/i.test(l)).join(' | '));
  await p.setViewportSize({ width: 390, height: 800 }); await p.click('[data-step="5"]'); await p.waitForTimeout(150);
  console.log('scrollWidth@390', await p.evaluate(() => document.documentElement.scrollWidth));
  console.log('ERR', errs); await b.close();
})();
