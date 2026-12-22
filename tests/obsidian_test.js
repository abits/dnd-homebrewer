// Öffnet Kopien der Beispiel-Vaults in der echten Obsidian-App und prüft, was der Pandoc-Teil nicht sehen kann:
// Links laut Obsidian, Darstellung in der Leseansicht, CSS-Snippet und das Einfügen der Vorlagen.
// Aufruf über tests/obsidian.sh
const { chromium } = require('playwright-core');
const { spawn } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

const root = path.join(__dirname, '..');
const out = path.join(root, '_build/obsidian');
let failed = 0;

function report(name, problems) {
  console.log(problems.length ? `FEHLER: ${name}` : `ok: ${name}`);
  for (const p of problems) console.log(`    ${p}`);
  failed += problems.length ? 1 : 0;
}

async function waitFor(what, fn, ms = 30000) {
  const end = Date.now() + ms;
  while (Date.now() < end) {
    const value = await fn();
    if (value) return value;
    await new Promise((r) => setTimeout(r, 200));
  }
  throw new Error(`Zeit abgelaufen: ${what}`);
}

// Startet Obsidian mit eigenem Profil, damit nie ein echter Vault berührt wird
async function withObsidian(vault, test) {
  const home = fs.mkdtempSync(path.join(os.tmpdir(), 'obsidian-'));
  fs.mkdirSync(path.join(home, 'obsidian'));
  fs.writeFileSync(path.join(home, 'obsidian/obsidian.json'),
    JSON.stringify({ updateDisabled: true, vaults: { test: { path: vault, ts: Date.now(), open: true } } }));
  const log = [];
  const app = spawn(process.env.OBSIDIAN_BIN, ['--no-sandbox', '--disable-gpu', '--remote-debugging-port=0'],
    { env: { ...process.env, HOME: home, XDG_CONFIG_HOME: home } });
  const exited = new Promise((r) => { app.on('exit', r); app.on('error', (e) => { log.push(String(e)); r(); }); });
  for (const s of [app.stdout, app.stderr]) s.on('data', (d) => log.push(String(d)));
  let browser;
  try {
    const url = await waitFor('Start von Obsidian', () => /DevTools listening on (ws:\S+)/.exec(log.join(''))?.[1]);
    browser = await chromium.connectOverCDP(url);
    const page = await waitFor('Obsidian-Fenster', () => browser.contexts()[0].pages()[0]);
    await page.waitForFunction(() => window.app?.workspace?.layoutReady
      && app.vault.getMarkdownFiles().every((f) => app.metadataCache.unresolvedLinks[f.path]));
    const errors = [];
    page.on('pageerror', (e) => errors.push(String(e)));
    await test(page);
    report('keine Skriptfehler', errors);
  } catch (e) {
    console.log(log.join(''));
    throw e;
  } finally {
    await browser?.close();
    app.kill();
    await exited;
    fs.rmSync(home, { recursive: true, force: true, maxRetries: 5 });
  }
}

async function checkLinks(page) {
  const unresolved = await page.evaluate(() => app.metadataCache.unresolvedLinks);
  report('alle Links und Embeds aufgelöst', Object.entries(unresolved)
    .flatMap(([file, links]) => Object.keys(links).map((l) => `${file}: ${l}`)));
}

// Leseansicht einer Notiz: Callouts, Farben aus dem Snippet, Embeds, Bilder, keine Markdown-Reste
async function checkNote(page, file, colors, shots) {
  await page.evaluate(async (file) => {
    await app.workspace.getLeaf(false).openFile(app.vault.getAbstractFileByPath(file),
      { state: { mode: 'preview' } });
  }, file);
  const source = fs.readFileSync(path.join(shots.vault, file), 'utf8').replace(/^(\s*>?\s*)(`{3,}|~{3,})[\s\S]*?^\1\2.*$/gm, '');
  const want = {};
  for (const [, type] of source.matchAll(/^[> ]*> ?\[!([^\]|]+)/gm)) want[type.toLowerCase()] = (want[type.toLowerCase()] || 0) + 1;

  const look = () => page.evaluate(({ want, colors }) => {
    const view = document.querySelector('.workspace-leaf.mod-active .markdown-reading-view');
    if (!view) return ['keine Leseansicht'];
    const problems = [];
    for (const [type, n] of Object.entries(want)) {
      const found = view.querySelectorAll(`.callout[data-callout="${CSS.escape(type)}"]`);
      if (found.length < n) problems.push(`[!${type}]: ${found.length} von ${n} als Callout dargestellt`);
      for (const el of found) {
        const color = getComputedStyle(el).getPropertyValue('--callout-color').trim();
        if (colors[type] && color !== colors[type]) { problems.push(`[!${type}]: Farbe ${color} statt ${colors[type]}`); break; }
        // Passt das Format der Farbe nicht zur Obsidian-Version, bleibt der Hintergrund durchsichtig
        if (getComputedStyle(el).backgroundColor === 'rgba(0, 0, 0, 0)') { problems.push(`[!${type}]: Farbe kommt nicht an`); break; }
      }
    }
    for (const el of view.querySelectorAll('.internal-embed')) {
      const img = el.querySelector('img');
      if (!el.classList.contains('is-loaded') || el.classList.contains('mod-empty') || (img && !img.naturalWidth)) problems.push(`Embed nicht geladen: ${el.getAttribute('src')}`);
    }
    const rest = view.innerText.match(/^\s*(\[!\w|!\[\[|\|? *:?-+:? *\|).*$/m);
    if (rest) problems.push(`Markdown nicht dargestellt: ${rest[0]}`);
    return problems;
  }, { want, colors });
  // Obsidian rendert nach und nach: warten, bis nichts mehr fehlt, sonst den letzten Stand melden
  let problems;
  await waitFor(file, async () => !(problems = await look()).length, 10000).catch(() => {});
  report(`Leseansicht ${file}`, problems);
  await page.screenshot({ path: path.join(shots.dir, `${file.replace(/[/ ]/g, '_').replace(/\.md$/, '')}.png`) });
}

// Vorlage so einfügen wie ein Mensch: Notiz anlegen, Befehl aufrufen, Namen tippen, Enter
async function insertTemplate(page, vault, name) {
  const title = `Probe ${name}`;
  const file = `${name === 'Buch' ? 'books' : 'adventures'}/${title}.md`;
  await page.evaluate(async (file) => {
    const note = await app.vault.create(file, '');
    await app.workspace.getLeaf(false).openFile(note, { state: { mode: 'source' }, active: true });
    app.workspace.activeEditor.editor.focus();
    app.commands.executeCommandById('insert-template');
  }, file);
  await page.locator('.prompt-input').fill(name);
  await page.locator('.suggestion-item.is-selected', { hasText: name }).waitFor();
  await page.keyboard.press('Enter');
  const want = fs.readFileSync(path.join(vault, `_vorlagen/${name}.md`), 'utf8').replaceAll('{{title}}', title).trim();
  let got;
  await waitFor(title, () => (got = fs.readFileSync(path.join(vault, file), 'utf8').trim()) === want, 10000).catch(() => {});
  report(`Vorlage ${name} eingefügt`, got === want ? [] : [`Inhalt weicht ab:\n${got}`]);
  return file;
}

async function testVault(name, extra) {
  console.log(`== ${name}`);
  const vault = path.join(out, name);
  const shots = { vault, dir: path.join(out, 'screenshots', name) };
  fs.cpSync(path.join(root, 'examples', name), vault, { recursive: true });
  fs.rmSync(path.join(vault, 'README.md'), { force: true }); // Doku fürs Repo, keine Notiz
  fs.mkdirSync(shots.dir, { recursive: true });
  const css = fs.readFileSync(path.join(vault, '.obsidian/snippets/dnd-callouts.css'), 'utf8');
  const colors = Object.fromEntries([...css.matchAll(/data-callout="([^"]+)"\] \{ --callout-color: ([^;]+);/g)].map((m) => [m[1], m[2]]));
  await withObsidian(vault, async (page) => {
    // Obsidian rendert nur den sichtbaren Teil, darum ein sehr hohes Fenster
    await page.setViewportSize({ width: 1200, height: 8000 });
    await extra?.(page, vault);
    await checkLinks(page);
    const files = await page.evaluate(() => app.vault.getMarkdownFiles().map((f) => f.path).sort());
    for (const file of files.filter((f) => !f.startsWith('_vorlagen/'))) await checkNote(page, file, colors, shots);
  });
}

(async () => {
  fs.rmSync(out, { recursive: true, force: true });
  await testVault('vault');
  await testVault('start', async (page, vault) => {
    const names = fs.readdirSync(path.join(vault, '_vorlagen')).map((f) => path.basename(f, '.md'));
    const files = [];
    for (const name of names) files.push(await insertTemplate(page, vault, name));
    // Alle eingefügten Notizen in das Buch aus der Vorlage einbetten, daraus baut die CI ein PDF
    await page.evaluate(async ({ book, notes }) => {
      await app.vault.append(app.vault.getAbstractFileByPath(book), `\n\n${notes.map((n) => `![[${n}]]`).join('\n\n')}\n`);
    }, { book: 'books/Probe Buch.md', notes: files.filter((f) => !f.startsWith('books/')).map((f) => path.basename(f, '.md')) });
    await page.waitForFunction(() => Object.keys(app.metadataCache.resolvedLinks['books/Probe Buch.md'] || {}).length > 0);
  });
  if (failed) { console.log(`${failed} Prüfung(en) fehlgeschlagen.`); process.exit(1); }
  console.log('Obsidian-Teststrecke bestanden.');
})().catch((e) => { console.error(e); process.exit(1); });
