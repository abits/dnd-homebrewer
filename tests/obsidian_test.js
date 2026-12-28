// Opens copies of the example vaults in the real Obsidian app and checks what the Pandoc part cannot see:
// links according to Obsidian, rendering in the reading view, the CSS snippet and inserting the templates.
// Run it through tests/obsidian.sh
const { chromium } = require('playwright-core');
const { spawn } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

const root = path.join(__dirname, '..');
const out = path.join(root, '_build/obsidian');
let failed = 0;

function report(name, problems) {
  console.log(problems.length ? `FAILED: ${name}` : `ok: ${name}`);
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
  throw new Error(`Timed out: ${what}`);
}

// Starts Obsidian with its own profile, so that a real vault is never touched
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
    const url = await waitFor('Obsidian to start', () => /DevTools listening on (ws:\S+)/.exec(log.join(''))?.[1]);
    browser = await chromium.connectOverCDP(url);
    const page = await waitFor('the Obsidian window', () => browser.contexts()[0].pages()[0]);
    await page.waitForFunction(() => window.app?.workspace?.layoutReady
      && app.vault.getMarkdownFiles().every((f) => app.metadataCache.unresolvedLinks[f.path]));
    const errors = [];
    page.on('pageerror', (e) => errors.push(String(e)));
    await test(page);
    report('no script errors', errors);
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
  report('all links and embeds resolved', Object.entries(unresolved)
    .flatMap(([file, links]) => Object.keys(links).map((l) => `${file}: ${l}`)));
}

// Reading view of a note: callouts, colors from the snippet, embeds, images, no leftover Markdown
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
    if (!view) return ['no reading view'];
    const problems = [];
    for (const [type, n] of Object.entries(want)) {
      const found = view.querySelectorAll(`.callout[data-callout="${CSS.escape(type)}"]`);
      if (found.length < n) problems.push(`[!${type}]: ${found.length} of ${n} rendered as a callout`);
      for (const el of found) {
        const color = getComputedStyle(el).getPropertyValue('--callout-color').trim();
        if (colors[type] && color !== colors[type]) { problems.push(`[!${type}]: color ${color} instead of ${colors[type]}`); break; }
        // If the color format does not fit the Obsidian version, the background stays transparent
        if (getComputedStyle(el).backgroundColor === 'rgba(0, 0, 0, 0)') { problems.push(`[!${type}]: color has no effect`); break; }
      }
    }
    for (const el of view.querySelectorAll('.internal-embed')) {
      const img = el.querySelector('img');
      if (!el.classList.contains('is-loaded') || el.classList.contains('mod-empty') || (img && !img.naturalWidth)) problems.push(`Embed not loaded: ${el.getAttribute('src')}`);
    }
    const rest = view.innerText.match(/^\s*(\[!\w|!\[\[|\|? *:?-+:? *\|).*$/m);
    if (rest) problems.push(`Markdown not rendered: ${rest[0]}`);
    return problems;
  }, { want, colors });
  // Obsidian renders bit by bit: wait until nothing is missing, otherwise report the last state
  let problems;
  await waitFor(file, async () => !(problems = await look()).length, 10000).catch(() => {});
  report(`reading view ${file}`, problems);
  await page.screenshot({ path: path.join(shots.dir, `${file.replace(/[/ ]/g, '_').replace(/\.md$/, '')}.png`) });
}

// Insert a template the way a person does: create a note, call the command, type the name, Enter
async function insertTemplate(page, vault, name) {
  const title = `Test ${name}`;
  const file = `${name === 'Book' ? 'books' : 'adventures'}/${title}.md`;
  await page.evaluate(async (file) => {
    const note = await app.vault.create(file, '');
    await app.workspace.getLeaf(false).openFile(note, { state: { mode: 'source' }, active: true });
    app.workspace.activeEditor.editor.focus();
    app.commands.executeCommandById('insert-template');
  }, file);
  await page.locator('.prompt-input').fill(name);
  await page.locator('.suggestion-item.is-selected', { hasText: name }).waitFor();
  await page.keyboard.press('Enter');
  const want = fs.readFileSync(path.join(vault, `_templates/${name}.md`), 'utf8').replaceAll('{{title}}', title).trim();
  let got;
  await waitFor(title, () => (got = fs.readFileSync(path.join(vault, file), 'utf8').trim()) === want, 10000).catch(() => {});
  report(`template ${name} inserted`, got === want ? [] : [`content differs:\n${got}`]);
  return file;
}

async function testVault(name, extra) {
  console.log(`== ${name}`);
  const vault = path.join(out, name);
  const shots = { vault, dir: path.join(out, 'screenshots', name) };
  fs.cpSync(path.join(root, 'examples', name), vault, { recursive: true });
  fs.rmSync(path.join(vault, 'README.md'), { force: true }); // docs for the repo, not a note
  fs.mkdirSync(shots.dir, { recursive: true });
  const css = fs.readFileSync(path.join(vault, '.obsidian/snippets/dnd-callouts.css'), 'utf8');
  const colors = Object.fromEntries([...css.matchAll(/^(.*data-callout=.*) \{ --callout-color: ([^;]+);/gm)]
    .flatMap((m) => [...m[1].matchAll(/data-callout="([^"]+)"/g)].map((t) => [t[1], m[2]])));
  await withObsidian(vault, async (page) => {
    // Obsidian only renders the visible part, hence a very tall window
    await page.setViewportSize({ width: 1200, height: 8000 });
    await extra?.(page, vault);
    await checkLinks(page);
    const files = await page.evaluate(() => app.vault.getMarkdownFiles().map((f) => f.path).sort());
    for (const file of files.filter((f) => !f.startsWith('_templates/'))) await checkNote(page, file, colors, shots);
  });
}

(async () => {
  fs.rmSync(out, { recursive: true, force: true });
  await testVault('vault');
  await testVault('start', async (page, vault) => {
    const names = fs.readdirSync(path.join(vault, '_templates')).map((f) => path.basename(f, '.md'));
    const files = [];
    for (const name of names) files.push(await insertTemplate(page, vault, name));
    // Embed all inserted notes in the book from the template, CI builds a PDF from it
    await page.evaluate(async ({ book, notes }) => {
      await app.vault.append(app.vault.getAbstractFileByPath(book), `\n\n${notes.map((n) => `![[${n}]]`).join('\n\n')}\n`);
    }, { book: 'books/Test Book.md', notes: files.filter((f) => !f.startsWith('books/')).map((f) => path.basename(f, '.md')) });
    await page.waitForFunction(() => Object.keys(app.metadataCache.resolvedLinks['books/Test Book.md'] || {}).length > 0);
  });
  if (failed) { console.log(`${failed} check(s) failed.`); process.exit(1); }
  console.log('Obsidian tests passed.');
})().catch((e) => { console.error(e); process.exit(1); });
