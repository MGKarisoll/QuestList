#!/usr/bin/env node
// Static check for the QuestList addon's Lua files.
//
//   cd tools && npm install     (once)
//   node tools/check.js         (checks every .lua file in the addon folder)
//   node tools/check.js path/to/File.lua ...
//
// Reports:
//   - syntax errors (parsed as Lua 5.1, the version WoW uses)
//   - names used as globals that are also declared local somewhere in the
//     same file: usually a function called before its `local` definition
//   - globals the file writes, and all globals it reads (for review)
// Exits with code 1 if there are syntax errors or likely scope bugs.

const fs = require('fs');
const path = require('path');
const luaparse = require('luaparse');

function checkFile(file) {
  console.log(`\n### ${file}`);
  const src = fs.readFileSync(file, 'utf8');

  let ast;
  try {
    ast = luaparse.parse(src, { luaVersion: '5.1', scope: true, locations: true });
  } catch (e) {
    console.log('SYNTAX ERROR:', e.message);
    return false;
  }
  console.log('Syntax OK (Lua 5.1)');

  const localNames = new Set();   // names declared local anywhere
  const globals = new Map();      // name -> Map(line -> isWrite)

  function walk(node, parent, key) {
    if (!node || typeof node !== 'object') return;
    if (Array.isArray(node)) { node.forEach(n => walk(n, parent, key)); return; }
    if (node.type === 'LocalStatement') node.variables.forEach(v => localNames.add(v.name));
    if (node.type === 'FunctionDeclaration' && node.isLocal && node.identifier) localNames.add(node.identifier.name);
    if (node.type === 'Identifier' && node.isLocal === false) {
      // Field names (a.b, a:b) and table keys ({ b = 1 }) aren't variables.
      const isField = parent && ((parent.type === 'MemberExpression' && key === 'identifier')
        || (parent.type === 'TableKeyString' && key === 'key'));
      if (!isField) {
        const write = !!parent && ((parent.type === 'AssignmentStatement' && key === 'variables')
          || (parent.type === 'FunctionDeclaration' && key === 'identifier'));
        if (!globals.has(node.name)) globals.set(node.name, new Map());
        const lines = globals.get(node.name);
        lines.set(node.loc.start.line, lines.get(node.loc.start.line) || write);
      }
    }
    for (const k of Object.keys(node)) {
      if (k === 'loc' || k === 'range') continue;
      walk(node[k], node, k);
    }
  }
  walk(ast, null, null);

  const fmt = lines => [...lines].map(([l, w]) => `${l}${w ? '(write)' : ''}`).join(', ');

  console.log('\n== Globals that are ALSO declared local somewhere (likely scope/order bugs) ==');
  let bad = 0;
  for (const [name, lines] of globals) {
    if (localNames.has(name)) { bad++; console.log(`  ${name}: lines ${fmt(lines)}`); }
  }
  if (!bad) console.log('  none');

  console.log('\n== Globals written by the file ==');
  for (const [name, lines] of globals) {
    const writes = [...lines].filter(([, w]) => w).map(([l]) => l);
    if (writes.length && !localNames.has(name)) console.log(`  ${name}: lines ${writes.join(', ')}`);
  }

  console.log('\n== Globals read (WoW API / Lua builtins — review) ==');
  console.log('  ' + [...globals.keys()].filter(n => !localNames.has(n)).sort().join(', '));

  return bad === 0;
}

let files = process.argv.slice(2);
if (!files.length) {
  const addonDir = path.join(__dirname, '..');
  files = fs.readdirSync(addonDir).filter(f => f.endsWith('.lua')).map(f => path.join(addonDir, f));
}

let ok = true;
for (const f of files) ok = checkFile(f) && ok;
process.exit(ok ? 0 : 1);
