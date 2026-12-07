#!/usr/bin/env node
// Writes input/capabilities/CapabilityStatement-hisp-ehr-server.json: the
// CapabilityStatement of the EHR FHIR server, with the same meaning as the
// one the backend serves at /metadata (apps/fhir/src/services/capability.ts,
// libs/fhir/src/mappers/capabilityStatement.ts). The search parameters are
// copied from SEARCH_PARAMS in apps/fhir/src/resources/handlers.ts.
// Differences from the backend are listed in docs/backend-follow-ups.md.
import fs from 'node:fs';

const CANONICAL = 'https://fhir.hisprwanda.org/ehr';
const sd = (id) => `${CANONICAL}/StructureDefinition/${id}`;
const LAST_UPDATED = ['_lastUpdated', 'date', 'Only listed by the backend for some types; it works on every type except Task.'];

// [type, profile id, search params [name, type, documentation?]]
const RESOURCES = [
  ['AllergyIntolerance', 'hisp-ehr-allergy-intolerance', [['patient', 'reference'], ['clinical-status', 'token'], LAST_UPDATED]],
  ['AuditEvent', null, [['date', 'date'], ['patient', 'reference'], ['agent', 'reference', 'Client id or staff user id']]],
  ['Condition', 'hisp-ehr-condition', [['patient', 'reference'], ['encounter', 'reference'], ['code', 'token'], ['verification-status', 'token'], LAST_UPDATED]],
  ['DiagnosticReport', 'hisp-ehr-diagnostic-report', [['patient', 'reference'], ['encounter', 'reference'], ['based-on', 'reference'], ['status', 'token'], ['code', 'token'], LAST_UPDATED]],
  ['Encounter', 'hisp-ehr-encounter', [['patient', 'reference'], ['date', 'date'], ['status', 'token'], ['class', 'token'], ['part-of', 'reference'], LAST_UPDATED]],
  ['Immunization', 'hisp-ehr-immunization', [['patient', 'reference'], ['date', 'date'], ['status', 'token'], ['vaccine-code', 'token'], LAST_UPDATED]],
  ['Location', 'hisp-ehr-location', [['organization', 'reference'], ['name', 'string']]],
  ['MedicationDispense', 'hisp-ehr-medication-dispense', [['patient', 'reference'], ['status', 'token'], ['prescription', 'reference'], LAST_UPDATED]],
  ['MedicationRequest', 'hisp-ehr-medication-request', [['patient', 'reference'], ['encounter', 'reference'], ['status', 'token'], ['code', 'token'], LAST_UPDATED]],
  ['Observation', 'hisp-ehr-observation', [['patient', 'reference'], ['encounter', 'reference'], ['category', 'token'], ['code', 'token'], ['date', 'date'], ['based-on', 'reference'], ['status', 'token'], LAST_UPDATED]],
  ['Organization', 'hisp-ehr-organization', [['identifier', 'token', 'Facility code, national facility id or uid'], ['name', 'string']]],
  ['Patient', 'hisp-ehr-patient', [['identifier', 'token', 'Any person identifier, the national id or the uid'], ['name', 'string'], ['family', 'string'], ['given', 'string'], ['birthdate', 'date'], ['gender', 'token'], ['phone', 'token'], LAST_UPDATED]],
  ['Practitioner', 'hisp-ehr-practitioner', [['identifier', 'token', 'Licence number or uid'], ['name', 'string']]],
  ['PractitionerRole', 'hisp-ehr-practitioner-role', [['practitioner', 'reference'], ['organization', 'reference']]],
  ['ServiceRequest', 'hisp-ehr-service-request', [['patient', 'reference'], ['encounter', 'reference'], ['status', 'token'], ['code', 'token'], ['requisition', 'token'], ['identifier', 'token'], LAST_UPDATED]],
  ['Specimen', 'hisp-ehr-specimen', [['patient', 'reference'], ['accession', 'token'], LAST_UPDATED]],
  ['Task', 'hisp-ehr-task', [['identifier', 'token', "The sending facility's Task identifier"], ['status', 'token']]],
];

const cs = {
  resourceType: 'CapabilityStatement',
  id: 'hisp-ehr-server',
  url: `${CANONICAL}/CapabilityStatement/hisp-ehr-server`,
  name: 'HispEhrServer',
  title: 'HISP EHR FHIR server',
  status: 'draft',
  experimental: false,
  date: '2026-12-07',
  publisher: 'HISP Rwanda',
  description:
    'What every HISP EHR FHIR server supports. Each deployment serves its own CapabilityStatement at [base]/metadata, with kind instance; it has the same content.',
  kind: 'capability',
  software: { name: 'HISP EHR' },
  fhirVersion: '4.0.1',
  format: ['json'],
  rest: [
    {
      mode: 'server',
      documentation:
        'Read and search only, plus Patient/$everything and one transaction (lab referrals). JSON only. Every request needs a bearer token; see the Security page.',
      security: {
        cors: true,
        service: [
          {
            coding: [
              {
                system: 'http://terminology.hl7.org/CodeSystem/restful-security-service',
                code: 'SMART-on-FHIR',
              },
            ],
            text: 'SMART Backend Services (client_credentials with private_key_jwt); see .well-known/smart-configuration',
          },
        ],
        description:
          'External systems use SMART Backend Services; staff use their EHR login with x-facility-id. Every query is limited to the caller\'s facilities.',
      },
      resource: RESOURCES.map(([type, profile, params]) => {
        const r = { type };
        if (profile) r.profile = sd(profile);
        r.interaction = [{ code: 'read' }, { code: 'search-type' }];
        r.searchParam = params.map(([name, t, documentation]) =>
          documentation ? { name, type: t, documentation } : { name, type: t },
        );
        if (type === 'Patient')
          r.operation = [
            {
              name: 'everything',
              definition: 'http://hl7.org/fhir/OperationDefinition/Patient-everything',
              documentation: 'Parameters _since, _count, _offset. See the Reading and searching page.',
            },
          ];
        return r;
      }),
      interaction: [
        {
          code: 'transaction',
          documentation: `Lab referrals only: one Task (intent order) with its ServiceRequests, Patient and Specimens. See ${CANONICAL}/lab-referral.html`,
        },
      ],
    },
  ],
};

fs.mkdirSync('input/capabilities', { recursive: true });
fs.writeFileSync(
  'input/capabilities/CapabilityStatement-hisp-ehr-server.json',
  JSON.stringify(cs, null, 2) + '\n',
);
console.log('Wrote input/capabilities/CapabilityStatement-hisp-ehr-server.json');
