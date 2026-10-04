// Exercise the smoke runner's launch boundary without a browser or network.
// Puppeteer's real config/cache resolver stays in use. Only installed-browser
// discovery and the expensive launch are replaced by controlled fixtures.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const work = fs.mkdtempSync(path.join(os.tmpdir(), 'physproof-browser-selection-'));
const runner = path.join(work, 'dashboard-smoke.js');
const installed = path.join(work, 'System Chrome');
const explicit = path.join(work, 'Explicit Chrome');
const configured = path.join(work, 'Configured Chrome');
const cache = path.join(work, 'cache');
const puppeteerPath = require.resolve('puppeteer');
const { PuppeteerNode } = require('puppeteer');
const cachePath = config => new PuppeteerNode({
  configuration: { cacheDirectory: cache, ...config }, isPuppeteerCore: false,
}).executablePath();
const defaultCached = cachePath({});
const configPath = path.join(work, '.puppeteerrc.cjs');
const env = { ...process.env };
for (const key of Object.keys(env)) {
  if (key.startsWith('PUPPETEER_')) delete env[key];
}
env.PUPPETEER_CACHE_DIR = cache;
let checks = 0;

try {
  fs.copyFileSync(path.join(__dirname, 'dashboard-smoke.js'), runner);
  fs.mkdirSync(path.join(work, 'node_modules/puppeteer'), { recursive: true });
  fs.writeFileSync(path.join(work, 'node_modules/puppeteer/index.js'), `
const p = require(${JSON.stringify(puppeteerPath)}).default;
const fs = require('node:fs');
const normalPath = p.executablePath;
p.executablePath = channel => {
  if (channel === undefined) return normalPath();
  if (channel !== 'chrome') throw new Error('Unexpected browser channel');
  fs.accessSync(${JSON.stringify(installed)});
  return ${JSON.stringify(installed)};
};
p.launch = async options => {
  // Report the executable the real browser launcher would consume.
  console.log('SELECTED:' + (options.executablePath || p.executablePath()));
  if (!options.args.includes('--use-gl=swiftshader'))
    throw new Error('Required SwiftShader launch flag lost');
  throw new Error('Fixture stops before browser process creation');
};
p.default = p;
module.exports = p;
`);
  for (const file of [installed, explicit, configured]) fs.writeFileSync(file, 'fixture');

  function check(name, expected, config = {}, overrides = {}) {
    fs.writeFileSync(configPath, 'module.exports = ' + JSON.stringify(config));
    const result = spawnSync(process.execPath,
      [runner, '--skip-server', '--url', 'https://dashboard.invalid'],
      { cwd: work, env: { ...env, ...overrides }, encoding: 'utf8', timeout: 10000 });
    assert.equal(result.status, 1, `${name}: fixture must stop before network access`);
    assert.ok(result.stdout.includes('SELECTED:' + expected + '\n'),
      `${name}: expected executable ${expected}\n${result.stdout}${result.stderr}`);
    assert.match(result.stderr, /Fixture stops before browser process creation/);
    console.log('PASS: ' + name);
    checks++;
  }

  // The s913 regression: missing default cache with installed Chrome.
  check('installed Chrome is used when the default cached browser is absent', installed);
  fs.mkdirSync(path.dirname(defaultCached), { recursive: true });
  fs.writeFileSync(defaultCached, 'fixture cached browser');
  check('a cached browser takes priority over installed Chrome', defaultCached);
  fs.unlinkSync(defaultCached);
  check('explicit environment executable wins over config', explicit,
    { executablePath: configured }, { PUPPETEER_EXECUTABLE_PATH: explicit });
  check('configuration executable is preserved', configured, { executablePath: configured });
  const missingExplicit = path.join(work, 'missing-explicit');
  check('missing explicit path is not silently replaced', missingExplicit,
    {}, { PUPPETEER_EXECUTABLE_PATH: missingExplicit });
  check('missing configured path is not silently replaced', missingExplicit,
    { executablePath: missingExplicit });
  check('Firefox configuration is not replaced with Chrome', cachePath({ defaultBrowser: 'firefox' }),
    { defaultBrowser: 'firefox' });
  check('an explicit Chrome version pin is preserved', cachePath({ chrome: { version: '123.4.5.6' } }),
    { chrome: { version: '123.4.5.6' } });
  fs.unlinkSync(installed);
  check('no installed browser preserves normal Puppeteer failure diagnostics', defaultCached);
  console.log(`Browser selection: ${checks} checks passed (no browser or network).`);
} finally {
  fs.rmSync(work, { recursive: true, force: true });
}
