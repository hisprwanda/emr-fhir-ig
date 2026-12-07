This page describes the HTTP API of a HISP EHR FHIR server: how to read and
search, `Patient/$everything`, paging, formats and errors. The formal
description is the [CapabilityStatement](CapabilityStatement-hisp-ehr-server.html).

### The server base

Every deployment of the EHR runs its own FHIR server. The base URL depends on
the deployment, for example `https://ehr.demo-hospital.test/fhir`. In this
guide `[base]` means that URL.

The base URL is **not** the canonical URL of this guide. The canonical URL
(`https://fhir.hisprwanda.org/ehr`) is a permanent name for profiles, code
systems and identifier systems. It never changes with the server.

The whole API answers `404` when FHIR is switched off in a deployment.

### Endpoints

| Request | What it does |
|---|---|
| `GET [base]/metadata` | The CapabilityStatement. No token needed. |
| `GET [base]/.well-known/smart-configuration` | How to get a token. No token needed. See [Security](security.html). |
| `POST [base]/auth/token` | Get an access token (SMART Backend Services). |
| `GET [base]/[type]/[id]` | Read one resource. |
| `GET [base]/[type]?[parameters]` | Search. |
| `POST [base]/[type]/_search` | Search, with the parameters in a form body (`application/x-www-form-urlencoded`). |
| `GET [base]/Patient/[id]/$everything` | A patient's whole record. |
| `POST [base]` | A transaction. **Only lab referrals** are accepted. See [Lab referral](lab-referral.html). |
| `GET [base]/AuditEvent?[parameters]` | The access log. See [Security](security.html#audit). |

There is no create, update, delete, history or `vread`. Other paths answer
`404` with an OperationOutcome.

### Formats

- JSON only. Responses are `application/fhir+json`.
- `_format` may be `json`, `application/json` or `application/fhir+json`.
  Anything else is `406 Not Acceptable`.
- An `Accept` header must allow `application/fhir+json`, `application/json`,
  `application/*` or `*/*`. Anything else is `406`.
- A request body must be `application/fhir+json` or `application/json`
  (a form body only for `_search` and the token endpoint). Anything else is
  `415 Unsupported Media Type`.
- Resources have no narrative (`text`).

### Searching

Each type supports the parameters listed in the
[CapabilityStatement](CapabilityStatement-hisp-ehr-server.html). All of them
are standard FHIR search parameters. Every search also supports `_id`,
`_count` and `_offset`.

| Rule | Detail |
|---|---|
| OR | Comma-separated values in one parameter: `status=final,preliminary`. |
| AND | Repeat the parameter: `date=ge2026-01-01&date=lt2026-02-01`. |
| Token | `system|code`, `|code` or `code`. A `code` search without a system also matches the local concept code. |
| Reference | `id`, `Type/id`, or an absolute URL. |
| Date | Prefixes `eq`, `ne`, `ge`, `le`, `gt`, `lt`. The precision of the value sets the range: `date=2026-03` is the whole month. |
| String | Case-insensitive starts-with by default (accents count); modifiers `:exact` (exact, case-sensitive) and `:contains`. |
| Other modifiers | Not supported. |
| `_lastUpdated` | Works on every type except Task. The CapabilityStatement lists it only for the clinical types (the backend will list it everywhere). |
| Order | Newest first, by last update. `_sort` is not supported. |
| Not supported | `_include`, `_revinclude`, `_sort`, `_summary`, `_elements`, `_total`, chained parameters. |

**Unknown parameters.** A parameter the server does not know is an error
(`400`). Send the header `Prefer: handling=lenient` to have unknown
parameters ignored instead. Task search is an exception: it ignores unknown
parameters and does not support `_lastUpdated`.

**Facility scope.** Every search and read only sees the facilities the caller
may see. A resource of another facility is `404`, as if it did not exist.

Example: [search for a patient by national id](Bundle-search-patient.html).

```
GET [base]/Patient?identifier=https://fhir.hisprwanda.org/ehr/sid/national-id|NID-0001
```

### Paging

| Parameter | Rule |
|---|---|
| `_count` | Page size. Default 20, maximum 100. A larger value is lowered to 100. |
| `_offset` | How many results to skip. Default 0. |

- `Bundle.total` is always filled.
- `Bundle.link` has `self`, and `next` and `previous` when there are more
  pages. Follow the links; they keep every other parameter.

### Patient/$everything

`GET [base]/Patient/[id]/$everything` returns one `searchset` Bundle:

1. The Patient (`search.mode = match`).
2. The patient's records, type by type, in this order: Encounter, Condition,
   AllergyIntolerance, Observation, ServiceRequest, Specimen,
   DiagnosticReport, MedicationRequest, MedicationDispense, Immunization. Inside
   a type, oldest first (`match`).
3. The Practitioners, Organizations and Locations these records refer to
   (`search.mode = include`).

| Parameter | Rule |
|---|---|
| `_since` | Only records updated at or after this time. The Patient and the included resources are always returned. |
| `_count`, `_offset` | Paging over the whole list, as for search. |

- Any other parameter (for example `_type`, `start`, `end`) is `400`.
- Types the token may not search are left out, not refused.
- At most 5000 records per type.
- A client allowed only to follow its lab referrals gets `404`.

Example: [Patient/$everything](Bundle-patient-everything.html).

### Errors

Every error is an [OperationOutcome](OperationOutcome-unknown-search-parameter.html)
with one issue of severity `error`. The HTTP status sets the issue code:

| HTTP status | Issue code | When |
|---|---|---|
| 400 | `invalid` | Bad parameter, bad date, unknown parameter, missing `x-facility-id` (staff) |
| 401 | `login` | No token, bad token, unknown or inactive client. The response has `WWW-Authenticate: Bearer realm="fhir"`. |
| 403 | `forbidden` | The token does not allow this interaction on this type, or no facility is in scope |
| 404 | `not-found` | Unknown resource, out of scope, unknown path, or FHIR switched off |
| 406 | `not-supported` | Unsupported `Accept` or `_format` |
| 409 | `conflict` | |
| 415 | `not-supported` | Unsupported request body |
| 422 | `processing` | A transaction that is not a valid lab referral |
| 429 | `throttled` | |
| 5xx | `exception` | Server error or timeout |

The token endpoint is OAuth, not FHIR: its errors are JSON
`{"error": "...", "error_description": "..."}` (see [Security](security.html)).
