// Keep the public trust label tied to the checked Lean tree, never a handwritten promise.
import fs from 'node:fs';
import path from 'node:path';
import {createHash} from 'node:crypto';
import {fileURLToPath} from 'node:url';
const root = fileURLToPath(new URL('../', import.meta.url));
// A publisher can select its exact current build receipt without replacing an
// immutable historical record. Selection never relaxes the validation below.
const defaultReceipt = 'META/validation-batch-publication-2026-10-13/full-build-final.json';
let receiptPath = process.env.PHYSPROOF_SURFACE_RECEIPT ?? defaultReceipt;
let checkOnly = false;
let selectionError = null;
let explicitReceipt = false;
const args = process.argv.slice(2);
for (let i = 0; i < args.length; i++) {
  if (args[i] === '--check') checkOnly = true;
  else if (args[i] === '--receipt') {
    if (explicitReceipt || i + 1 >= args.length || args[i + 1].startsWith('--')) {
      selectionError = 'Expected exactly one --receipt followed by a repository-relative path';
    } else {
      explicitReceipt = true;
      receiptPath = args[++i];
    }
  } else selectionError = 'Unknown option: ' + args[i];
}
const hashPattern = /^[a-f0-9]{64}$/;
const failures = [];
const requireCheck = (condition, reason) => { if (!condition) throw new Error(reason); };

// Reject escaping paths and symlinks, including symlinked parent directories.
function readRegularFile(relativePath) {
  requireCheck(typeof relativePath === 'string' && relativePath.length > 0 &&
    !path.isAbsolute(relativePath) && !relativePath.includes('\\'), 'Invalid receipt path');
  const parts = relativePath.split('/');
  requireCheck(parts.every(part => part && part !== '.' && part !== '..'), 'Invalid receipt path');
  let current = root;
  for (let i = 0; i < parts.length; i++) {
    current = path.join(current, parts[i]);
    const stat = fs.lstatSync(current);
    requireCheck(i === parts.length - 1 ? stat.isFile() : stat.isDirectory(),
      'Expected a regular file: ' + relativePath);
  }
  return fs.readFileSync(current);
}
const sha = bytes => createHash('sha256').update(bytes).digest('hex');

function currentInputs() {
  const files = ['PhysProof.lean', 'lake-manifest.json', 'lean-toolchain'];
  const configs = ['lakefile.lean', 'lakefile.toml'].filter(file => fs.existsSync(path.join(root, file)));
  requireCheck(configs.length > 0, 'Missing Lake build configuration');
  files.push(...configs);
  function walk(directory) {
    requireCheck(fs.lstatSync(path.join(root, directory)).isDirectory(),
      'Expected a source directory: ' + directory);
    for (const entry of fs.readdirSync(path.join(root, directory), {withFileTypes: true})) {
      requireCheck(!entry.isSymbolicLink(), 'Symlink in Lean source tree: ' + directory + '/' + entry.name);
      const relativePath = directory + '/' + entry.name;
      if (entry.isDirectory()) walk(relativePath);
      else if (entry.name.endsWith('.lean')) {
        requireCheck(entry.isFile(), 'Expected a Lean source file: ' + relativePath);
        files.push(relativePath);
      }
    }
  }
  walk('PhysProof');
  requireCheck(files.some(file => file.startsWith('PhysProof/')), 'Empty Lean source tree');
  return files.sort();
}

let receipt = {};
let readableReceipt = false;
try {
  requireCheck(selectionError === null, selectionError);
  receipt = JSON.parse(readRegularFile(receiptPath));
  readableReceipt = true;
  requireCheck(receipt !== null && typeof receipt === 'object' && !Array.isArray(receipt), 'Invalid receipt object');
  requireCheck(receipt.schema_version === 1, 'Unsupported receipt schema');
  requireCheck(receipt.exit_code === 0, 'Build did not exit successfully');
  requireCheck(typeof receipt.checked_at === 'string' && Number.isFinite(Date.parse(receipt.checked_at)), 'Invalid check date');
  requireCheck(typeof receipt.revision === 'string' && /^[a-f0-9]{40}$/.test(receipt.revision), 'Invalid source revision');
  requireCheck(typeof receipt.scope === 'string' && receipt.scope.trim().length > 0, 'Missing build scope');
  requireCheck(receipt.inputs !== null && typeof receipt.inputs === 'object' && !Array.isArray(receipt.inputs), 'Missing input hashes');
  const actual = currentInputs();
  const recorded = Object.keys(receipt.inputs).sort();
  requireCheck(recorded.length > 0 && actual.length === recorded.length &&
    actual.every((file, index) => file === recorded[index]), 'Receipt does not cover the complete current Lean source and build configuration');
  for (const file of actual) {
    requireCheck(typeof receipt.inputs[file] === 'string' && hashPattern.test(receipt.inputs[file]) &&
      sha(readRegularFile(file)) === receipt.inputs[file], 'Input hash mismatch: ' + file);
  }
  requireCheck(typeof receipt.log_sha256 === 'string' && hashPattern.test(receipt.log_sha256), 'Missing build log hash');
  const log = readRegularFile(receipt.log);
  requireCheck(log.length > 0 && sha(log) === receipt.log_sha256, 'Build log hash mismatch');
  requireCheck(Number.isInteger(receipt.jobs) && receipt.jobs > 0 &&
    log.toString('utf8').split(/\r?\n/).includes('Build completed successfully (' + receipt.jobs + ' jobs).'),
    'Build log lacks the recorded successful completion');
} catch (error) {
  failures.push(error.message);
}
const verified = failures.length === 0;
const output = {
  verified,
  checked_at: typeof receipt?.checked_at === 'string' ? receipt.checked_at : null,
  revision: typeof receipt?.revision === 'string' ? receipt.revision : null,
  scope: verified ? receipt.scope : 'Verification unavailable: ' + failures.join('; '),
  receipt: readableReceipt
    ? 'https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/main/item/' +
      receiptPath.split('/').map(encodeURIComponent).join('/')
    : null,
};
// Read-only validation is useful before regenerating the dashboard bundle.
if (checkOnly) {
  console.log(JSON.stringify(output));
  process.exitCode = verified ? 0 : 1;
} else {
  fs.writeFileSync(root + 'dashboard/src/lib/surface-receipt.js', '// GENERATED by scripts/build-surface-receipt.mjs\nexport const SURFACE_RECEIPT = '+JSON.stringify(output)+';\n');
  console.log('surface trust receipt: ' + (verified ? receipt.scope : output.scope));
}
