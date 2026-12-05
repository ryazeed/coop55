// Opens every page as a guest and as each role; counts JavaScript errors and failed loads.
// Usage: node tests/smoke.js http://localhost/coop55 <path to the coop55 folder>
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const B = process.argv[2], ROOT = process.argv[3];
const pub = ['index', 'about', 'faq', 'privacy', 'contact', 'login', 'register'].map(p => '/' + p + '.html');
const roles = { '': null, student: 'ahmed.almousa@jic.edu.sa', company: 'coop@easternlogistics.sa', supervisor: 'abdullah.alrumi@jic.edu.sa', admin: 'coop.office@jic.edu.sa' };
(async () => {
  const b = await chromium.launch(); let opened = 0, bad = [];
  for (const [role, email] of Object.entries(roles)) {
    const ctx = await b.newContext(); await ctx.route(/fonts\.(googleapis|gstatic)\.com/, r => r.fulfill({ status: 200, contentType: 'text/css', body: '' }));
    const p = await ctx.newPage(); let errs = [];
    p.on('pageerror', e => errs.push(e.message)); p.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
    if (email) { await p.request.post(B + '/api/auth.php', { data: { op: 'login', email, password: 'Coop@2026' } }); }
    const pages = role ? fs.readdirSync(path.join(ROOT, role)).filter(f => f.endsWith('.html')).map(f => `/${role}/${f}`).concat(pub) : pub;
    for (const u of pages) {
      errs = []; const r = await p.goto(B + u); await p.waitForTimeout(500); opened++;
      if (!r || r.status() >= 400 || errs.length) bad.push(`${role || 'guest'} ${u}: ${r && r.status()} ${errs.join(' | ')}`);
    }
    await ctx.close();
  }
  await b.close();
  console.log(bad.join('\n')); console.log(`${opened} pages opened, ${bad.length} with problems`);
})();
