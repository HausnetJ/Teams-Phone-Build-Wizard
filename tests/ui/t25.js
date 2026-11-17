const { chromium } = require('playwright'); const fs = require('fs');
(async () => {
  const b = await chromium.launch(); const ctx = await b.newContext({ viewport: { width: 390, height: 900 } });
  await ctx.addInitScript(() => { window.__files = []; window.claude = { use: async () => ({ save: async ({ filename, data }) => { window.__files.push({ filename, text: typeof data === 'string' ? data : '' }); return true; } }) }; });
  const p = await ctx.newPage(); const errs = []; p.on('pageerror', e => errs.push(e.message)); p.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await p.goto('file://' + process.cwd() + '/full.html'); await p.waitForTimeout(500);
  // review: readiness section
  await p.click('[data-step="6"]'); await p.waitForTimeout(200);
  const rd = await p.$eval('[data-sec="readiness"]', e => e.innerText).catch(e => 'MISSING ' + e.message);
  console.log('READINESS:\n' + rd.slice(0, 900));
  console.log('stale before:', await p.$$eval('.stale', e => e.length));
  // download update script -> mark; then change a setting -> stale
  await p.click('[data-step="7"]'); await p.waitForTimeout(150);
  await p.click('[data-save-tpl="tpl-update"]'); await p.waitForTimeout(300);
  const f = (await p.evaluate(() => window.__files)).pop();
  console.log('file', f.filename, 'fp in script:', (f.text.match(/fingerprint = '([^']+)'/) || [])[1], 'gen:', (f.text.match(/generated = '([^']+)'/) || [])[1]);
  console.log('ui fp:', await p.$eval('.small.muted code', e => e.textContent).catch(() => 'none'));
  fs.writeFileSync('live-sample.json', JSON.stringify({ kind: 'teams-live-setup', collectedAt: new Date().toISOString(), aa: { name: 'x', displayName: 'Example Co', greeting: 'Hello from live', menuPrompt: '', options: [{ key: '1', targetType: 'Queue', target: 'Sales' }, { key: '3', targetType: 'Voicemail', target: 'sales@example.ca' }], afterGreeting: '', afterMode: 'action', afterAction: 'Disconnect', afterTarget: '', afterOptions: [], afterMenuPrompt: '', holidayGreeting: '', holidays: ['2026-12-25', '2026-12-26'], hours: { readable: true, complement: true, perDay: { Monday: [{ start: '08:30', end: '16:30' }], Tuesday: [{ start: '08:30', end: '16:30' }], Wednesday: [{ start: '08:30', end: '16:30' }], Thursday: [{ start: '08:30', end: '16:30' }], Friday: [{ start: '08:30', end: '16:30' }], Saturday: [], Sunday: [] } }, closedNow: false, editors: [] }, queues: { name: 'Sales', displayName: '', agents: ['alex.morgan@example.ca'], timeout: 45, timeoutAction: 'Voicemail', timeoutTarget: 'sales@example.ca', routing: 'Attendant', presence: true, editors: [] } }));
  await p.setInputFiles('#file-live', 'live-sample.json'); await p.waitForTimeout(300);
  const rows = await p.$$eval('.live-tbl tbody tr', r => r.map(x => x.innerText.replace(/\s+/g, ' ')));
  console.log('DIFF ROWS', rows.length); rows.forEach(r => console.log('  ', r));
  await p.click('[data-use-live="*"]'); await p.waitForTimeout(200);
  console.log('after use-all rows:', await p.$$eval('.live-tbl tbody tr', r => r.length), 'stale banners:', await p.$$eval('.stale', e => e.length));
  const st = await p.evaluate(() => JSON.parse(localStorage.getItem('tpw-projects-v2')));
  const S = st.projects[st.current]; console.log('hours', JSON.stringify(S.aa.hours).slice(0, 160), 'hol', JSON.stringify(S.aa.holidays), 'opts', JSON.stringify(S.aa.options));
  const sw = await p.evaluate(() => document.documentElement.scrollWidth); console.log('scrollWidth', sw);
  await p.screenshot({ path: 'shot-manage.png', fullPage: false });
  await p.click('[data-step="6"]'); await p.waitForTimeout(200); await p.screenshot({ path: 'shot-review.png' });
  // zip
  console.log('ERR', errs); await b.close();
})();
