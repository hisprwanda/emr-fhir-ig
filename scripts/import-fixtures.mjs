#!/usr/bin/env node
// Imports the backend's golden mapper outputs as IG examples.
//
//   node scripts/import-fixtures.mjs ../emr-backend/libs/fhir/src/tests/fixtures
//
// For every <type>/<case>.expected.json it writes input/examples/<Type>-<id>.json
// (Bundles: Bundle-<case>.json), after:
//   - renaming the canonical base, the profile URLs and the extension URL to
//     this IG's names;
//   - using the deployment ids `demo-hospital` and `demo-clinic`;
//   - replacing names, places, phone numbers, facility codes and the country
//     with obviously fake values, so no example looks like a real person or a
//     real facility.
// It fails when any text of the old brand name is left.
import fs from 'node:fs';
import path from 'node:path';

const OLD_BASE = 'https://fhir.eseni.hisp.tech';
const NEW_BASE = 'https://fhir.hisprwanda.org/ehr';

const src = process.argv[2];
if (!src || !fs.existsSync(src)) {
  console.error('Usage: node scripts/import-fixtures.mjs <backend fixtures folder>');
  process.exit(1);
}
const out = path.resolve('input/examples');
fs.mkdirSync(out, { recursive: true });

const kebab = (s) => s.replace(/([a-z])([A-Z])/g, '$1-$2').toLowerCase();

/** Exact string → fake string. Applied to whole JSON string values. */
const VALUES = {
  Uwase: 'Example', Doko: 'Sample', Kossi: 'Test', Ngaba: 'Demo',
  Aline: 'Ann', Awa: 'Beth', Jean: 'John', Paul: 'Peter', Marie: 'Mary',
  'Awa Doko': 'Beth Sample', 'Jean Paul Ngaba': 'John Peter Demo',
  'Centre de Santé de Boy-Rabe': 'Demo Health Centre',
  'CS Boy-Rabe': 'DHC', 'CS Bimbo': 'Sample Clinic',
  'Hôpital B': 'Demo Hospital B', 'Test Facility A': 'Demo Facility A',
  'CF-TESTA': 'DEMO-A', 'CF-TESTB': 'DEMO-B', 'CF-0311': 'NF-0001', 'CS-BR': 'DHC-01',
  'https://ordre-medecins.cf/sid/licence': 'https://licensing-body.test/sid/licence',
  'https://other.example/task': 'https://other-ehr.test/task',
};

const FAKE_ADDRESS = {
  state: 'Region 1',
  district: 'District 11',
  city: 'Commune 111',
  line: ['Village A'],
  text: 'Region 1, District 11, Sector 111, Commune 111, Village A, Example Country',
  country: 'Example Country',
};

function fakeAddress(a) {
  const r = {};
  for (const k of Object.keys(a)) if (k in FAKE_ADDRESS) r[k] = FAKE_ADDRESS[k];
  return r;
}

function fixString(s) {
  if (s in VALUES) return VALUES[s];
  // Conditional URLs (Type?identifier=system|value) are URL-encoded.
  if (/^[A-Z][A-Za-z]+\?identifier=/.test(s)) {
    return s.replace(/identifier=([^&]+)/, (_, token) =>
      `identifier=${encodeURIComponent(fixString(decodeURIComponent(token)))}`,
    );
  }
  return s
    .replace(
      new RegExp(`${OLD_BASE}/StructureDefinition/Eseni([A-Za-z]+)`, 'g'),
      (_, n) => `${NEW_BASE}/StructureDefinition/hisp-ehr-${kebab(n)}`,
    )
    .replace(`${OLD_BASE}/StructureDefinition/case-status`, `${NEW_BASE}/StructureDefinition/condition-case-status`)
    .replaceAll(OLD_BASE, NEW_BASE)
    .replaceAll('/deployment/test-deployment/', '/deployment/demo-hospital/')
    .replaceAll('/deployment/site-a/', '/deployment/demo-clinic/')
    .replaceAll('https://eseni.example/backend/fhir', 'https://ehr.demo-hospital.test/fhir')
    .replace(/^\+2367000000(\d)$/, '+000000000$1')
    .replace(/^eSENI/, 'DEMO')
    .replaceAll('Boy-Rabe', 'Village A');
}

function fix(v, key) {
  if (typeof v === 'string') return fixString(v);
  if (Array.isArray(v)) return v.map((x) => fix(x, key));
  if (v && typeof v === 'object') {
    if (key === 'address') return fakeAddress(v);
    const r = {};
    for (const [k, x] of Object.entries(v)) r[k] = fix(x, k);
    return r;
  }
  return v;
}

const written = new Map();
let count = 0;
for (const dir of fs.readdirSync(src).sort()) {
  const full = path.join(src, dir);
  if (!fs.statSync(full).isDirectory()) continue;
  for (const file of fs.readdirSync(full).sort()) {
    if (!file.endsWith('.expected.json')) continue;
    const name = file.replace('.expected.json', '');
    let res = fix(JSON.parse(fs.readFileSync(path.join(full, file), 'utf8')));
    if (res.resourceType === 'Bundle') res = { resourceType: 'Bundle', id: `${dir}-${name}`.toLowerCase(), ...res };
    if (!res.id) {
      console.error(`${dir}/${file} has no id`);
      process.exit(1);
    }
    let target = `${res.resourceType}-${res.id}.json`;
    if (written.has(target)) {
      // The same id in two fixtures: keep both, the second with a suffix.
      res.id = `${res.id}-${name}`.slice(0, 64);
      target = `${res.resourceType}-${res.id}.json`;
    }
    written.set(target, `${dir}/${file}`);
    const text = JSON.stringify(res, null, 2) + '\n';
    if (/eseni/i.test(text)) {
      console.error(`${dir}/${file}: old brand text left: ${text.match(/.{0,40}eseni.{0,40}/i)[0]}`);
      process.exit(1);
    }
    fs.writeFileSync(path.join(out, target), text);
    count++;
  }
}
console.log(`Imported ${count} examples into input/examples`);
for (const [t, s] of written) console.log(`  ${t}  <-  ${s}`);
