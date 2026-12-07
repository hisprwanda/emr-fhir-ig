#!/usr/bin/env node
// Builds the API and exchange examples from the imported resource examples
// (run scripts/import-fixtures.mjs first):
//   - Bundle-search-patient: a searchset (GET Patient?identifier=...)
//   - Bundle-patient-everything: Patient/$everything
//   - Bundle-lab-referral: the transaction facility A posts to facility B
//   - Bundle-lab-referral-accepted / -rejected: B's transaction-responses
//   - OperationOutcome-unknown-search-parameter
//   - AuditEvent-1024
// The shapes follow the backend code: libs/fhir/src/bundle/*.ts,
// apps/fhir/src/services/everything.ts and referral/referralReceiver.ts.
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

const DIR = path.resolve('input/examples');
const BASE = 'https://ehr.demo-hospital.test/fhir';
const CANONICAL = 'https://fhir.hisprwanda.org/ehr';
const DEPLOYMENT = 'demo-hospital';

const load = (type, id) =>
  JSON.parse(fs.readFileSync(path.join(DIR, `${type}-${id}.json`), 'utf8'));
const save = (res) => {
  fs.writeFileSync(
    path.join(DIR, `${res.resourceType}-${res.id}.json`),
    JSON.stringify(res, null, 2) + '\n',
  );
  console.log(`  ${res.resourceType}-${res.id}.json`);
};

/** RFC 4122 UUID v5 in the URL namespace, as libs/fhir/src/uuid.ts. */
function uuidV5(name) {
  const ns = Buffer.from('6ba7b8119dad11d180b400c04fd430c8', 'hex');
  const hash = crypto.createHash('sha1').update(ns).update(name).digest();
  hash[6] = (hash[6] & 0x0f) | 0x50;
  hash[8] = (hash[8] & 0x3f) | 0x80;
  const h = hash.subarray(0, 16).toString('hex');
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-${h.slice(12, 16)}-${h.slice(16, 20)}-${h.slice(20)}`;
}

const isLiteral = (r) => /^[A-Z][A-Za-z]+\/[A-Za-z0-9\-.]{1,64}$/.test(r);

function walk(value, visit) {
  if (Array.isArray(value)) return value.forEach((v) => walk(v, visit));
  if (!value || typeof value !== 'object') return;
  if (typeof value.reference === 'string') visit(value);
  Object.values(value).forEach((v) => walk(v, visit));
}

/** As pruneReferences(): a reference outside the set keeps only its display. */
function prune(resources) {
  const present = new Set(resources.map((r) => `${r.resourceType}/${r.id}`));
  for (const r of resources)
    walk(r, (ref) => {
      if (isLiteral(ref.reference) && !present.has(ref.reference)) {
        ref.display = ref.display ?? 'Not shared';
        delete ref.reference;
      }
    });
  return resources;
}

/** As transactionBundle(): conditional PUT on the source identifier, urn:uuid references. */
function transaction(id, resources) {
  const keyed = new Map();
  for (const r of resources) {
    const key = r.identifier.find((i) => i.system.includes('/sid/deployment/'));
    const local = `${r.resourceType}/${r.id}`;
    keyed.set(local, {
      resource: structuredClone(r),
      key,
      fullUrl: `urn:uuid:${uuidV5(`${CANONICAL}/deployment/${DEPLOYMENT}/${local}`)}`,
    });
  }
  const entry = [];
  for (const { resource, key, fullUrl } of keyed.values()) {
    walk(resource, (ref) => {
      const target = keyed.get(ref.reference);
      if (target) ref.reference = target.fullUrl;
    });
    const type = resource.resourceType;
    delete resource.id;
    delete resource.meta.lastUpdated;
    entry.push({
      fullUrl,
      resource,
      request: {
        method: 'PUT',
        url: `${type}?identifier=${encodeURIComponent(`${key.system}|${key.value}`)}`,
      },
    });
  }
  return { resourceType: 'Bundle', id, type: 'transaction', entry };
}

function searchset(id, matches, includes, selfUrl, extra = {}) {
  return {
    resourceType: 'Bundle',
    id,
    type: 'searchset',
    total: extra.total ?? matches.length + includes.length,
    link: [{ relation: 'self', url: selfUrl }, ...(extra.links ?? [])],
    entry: [
      ...matches.map((resource) => ({
        fullUrl: `${BASE}/${resource.resourceType}/${resource.id}`,
        resource,
        search: { mode: 'match' },
      })),
      ...includes.map((resource) => ({
        fullUrl: `${BASE}/${resource.resourceType}/${resource.id}`,
        resource,
        search: { mode: 'include' },
      })),
    ],
  };
}

console.log('Writing:');

// 0. Resources the imported fixtures refer to but that have no fixture of
// their own. Each is a copy of a similar example with a new id.
function derive(type, fromId, newId, change) {
  const r = load(type, fromId);
  r.id = newId;
  r.identifier[0].value = newId.replace(/^visit-/, '');
  change(r);
  save(r);
}
derive('Encounter', 'visit-Vis00000001', 'visit-Vis00000002', (r) => {
  r.status = 'in-progress';
  r.class = { system: 'http://terminology.hl7.org/CodeSystem/v3-ActCode', code: 'AMB', display: 'ambulatory' };
  r.type = [{ text: 'Consultation' }];
  r.period = { start: '2026-03-01T08:00:00Z' };
  delete r.diagnosis;
  delete r.hospitalization;
  delete r.location;
});
derive('Condition', 'Dia00000001', 'Dia00000002', (r) => {
  r.code = load('Condition', 'Dia00000003').code;
});
derive('ServiceRequest', 'Ord00000003', 'Ord00000002', (r) => {
  r.status = 'active';
});
derive('ServiceRequest', 'Ord00000001', 'Ord00000004', (r) => {
  r.requisition.value = 'REQ-2026-0002';
});

// 1. Search: Patient by national id.
const patient = load('Patient', 'Pat00000001');
const nid = patient.identifier.find((i) => i.use === 'official');
const q = new URLSearchParams({ identifier: `${nid.system}|${nid.value}`, _count: '20', _offset: '0' });
save(searchset('search-patient', [patient], [], `${BASE}/Patient?${q}`));

// 2. Patient/$everything: the patient, the chart (match, by type, oldest
// first), then referenced Organizations, Locations, Practitioners (include).
const chart = [
  load('Encounter', 'visit-Vis00000001'),
  load('Encounter', 'visit-Vis00000002'),
  load('Encounter', 'Enc00000001'),
  load('Condition', 'Dia00000001'),
  load('Condition', 'Dia00000002'),
  load('AllergyIntolerance', 'All00000001'),
  load('Observation', 'Obs00000002'),
  load('Observation', 'Obs00000007'),
  load('ServiceRequest', 'Ord00000001'),
  load('Specimen', 'Smp00000001'),
  load('DiagnosticReport', 'Ord00000001'),
  load('MedicationRequest', 'Pri00000001'),
  load('MedicationDispense', 'Dsl00000001'),
  load('Immunization', 'Imm00000001'),
].filter((r) => {
  let mine = false;
  walk(r, (ref) => { if (ref.reference === 'Patient/Pat00000001') mine = true; });
  return mine;
});
const included = [
  load('Location', 'FacA0000001'),
  load('Location', 'dep-Dep00000001'),
  load('Organization', 'FacA0000001'),
  load('Practitioner', 'Prov0000001'),
];
const ev = new URLSearchParams({ _count: '100', _offset: '0' });
save(
  searchset(
    'patient-everything',
    [patient, ...chart],
    included,
    `${BASE}/Patient/Pat00000001/$everything?${ev}`,
  ),
);

// 3. Lab referral: facility A sends Patient, its Organization, the
// ServiceRequest (without encounter), its Specimen and the Task.
const sr = load('ServiceRequest', 'Ord00000001');
delete sr.encounter;
const task = load('Task', 'TskA0000001');
task.basedOn = [{ reference: 'ServiceRequest/Ord00000001' }];
const referral = transaction(
  'lab-referral',
  prune([
    load('Patient', 'Pat00000001'),
    load('Organization', 'FacA0000001'),
    sr,
    load('Specimen', 'Smp00000001'),
    task,
  ]),
);
save(referral);

// 4. Facility B's answers: one entry per request entry; the Task entry points
// at the Task B now serves. A rejected referral is also 201 Created.
const response = (id, taskId) => ({
  resourceType: 'Bundle',
  id,
  type: 'transaction-response',
  entry: referral.entry.map((e) =>
    e.resource.resourceType === 'Task'
      ? { response: { status: '201 Created', location: `Task/${taskId}/_history/1` } }
      : { response: { status: '200 OK' } },
  ),
});
save(response('lab-referral-accepted', 'Tsk00000001'));
save(response('lab-referral-rejected', 'Tsk00000002'));

// 5. An error: unknown search parameter (400).
save({
  resourceType: 'OperationOutcome',
  id: 'unknown-search-parameter',
  issue: [
    {
      severity: 'error',
      code: 'invalid',
      diagnostics: 'Unknown search parameter(s): colour',
    },
  ],
});

// 6. An audit record: a SMART client read a Patient.
save({
  resourceType: 'AuditEvent',
  id: '1024',
  type: {
    system: 'http://dicom.nema.org/resources/ontology/DCM',
    code: '110100',
    display: 'Application Activity',
  },
  subtype: [{ system: 'http://hl7.org/fhir/restful-interaction', code: 'read' }],
  action: 'R',
  recorded: '2026-03-02T10:00:00Z',
  outcome: '0',
  outcomeDesc: 'HTTP 200',
  agent: [
    {
      type: { text: 'External system (SMART client)' },
      who: {
        identifier: { system: `${BASE}/smart-clients`, value: 'national-hie' },
        display: 'national-hie',
      },
      requestor: true,
      network: { address: '192.0.2.10', type: '2' },
    },
  ],
  source: { observer: { display: `HISP EHR ${DEPLOYMENT}` } },
  entity: [
    {
      what: { reference: 'Patient/Pat00000001' },
      type: {
        system: 'http://terminology.hl7.org/CodeSystem/audit-entity-type',
        code: '2',
        display: 'System Object',
      },
    },
  ],
});
