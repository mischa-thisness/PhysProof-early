// Local candidate smoke harness only. The normal deployment pipeline remains required.
import fs from 'node:fs';
import path from 'node:path';
import {pathToFileURL, fileURLToPath} from 'node:url';
import {createHash} from 'node:crypto';
import assert from 'node:assert/strict';
const meta = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(meta, '../..');
const config = path.join(root, 'dashboard/esbuild.config.mjs');
let source = fs.readFileSync(config, 'utf8');
const expected = "9cfe2170b251658b2bc612ab93e752962ea44a298d204805cca045652076c457";
assert.equal(createHash('sha256').update(source).digest('hex'), expected, 'original build configuration unchanged');
const exclusions = JSON.parse(fs.readFileSync(path.join(meta, 'bundle-generator-exclusions.json')));
assert.equal(exclusions.length, 9);
for (const {exact_call, reason} of exclusions) {
  assert.equal(source.split(exact_call).length, 2, 'exact generator call occurs once');
  assert.ok(exact_call.startsWith('execFileSync('));
  source = source.replace(exact_call, '// Local smoke excludes this generator: ' + reason);
}
assert.equal(source.split("import { build } from 'esbuild';").length, 2);
source = source.replace("import { build } from 'esbuild';", 'import { build } from ' + JSON.stringify(pathToFileURL(path.join(root, 'dashboard/node_modules/esbuild/lib/main.js')).href) + ';');
source = source.replaceAll('import.meta.url', JSON.stringify(pathToFileURL(config).href));
process.chdir(path.join(root, 'dashboard'));
console.log('Local smoke: identical bundle stages/options; nine enumerated generator calls excluded; original config SHA256 ' + expected);
await import('data:text/javascript;base64,' + Buffer.from(source).toString('base64'));
