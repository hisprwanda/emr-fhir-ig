Every FHIR request needs a bearer token. There are two kinds of callers:

- **External systems** (a national server, another facility, a registry) use
  [SMART Backend Services](https://hl7.org/fhir/smart-app-launch/backend-services.html).
- **Staff** of the EHR use their normal EHR login.

Either way, the server decides which facilities the caller may see, and every
query is limited to them.

### SMART Backend Services

The EHR follows the SMART Backend Services flow: `client_credentials` with a
signed JWT client assertion (`private_key_jwt`). This guide does not claim
conformance to the SMART App Launch IG; it describes what the server does.

#### Discovery

`GET [base]/.well-known/smart-configuration` returns:

```json
{
  "token_endpoint": "[base]/auth/token",
  "grant_types_supported": ["client_credentials"],
  "token_endpoint_auth_methods_supported": ["private_key_jwt"],
  "token_endpoint_auth_signing_alg_values_supported": ["RS384", "ES384"],
  "scopes_supported": ["system/*.read", "system/*.rs", "system/Patient.read", "system/AuditEvent.read"],
  "capabilities": ["client-confidential-asymmetric", "permission-v1", "permission-v2"]
}
```

#### Registering a client

There is no self-registration. An administrator of the deployment registers
each client with:

- a client id;
- its public key: a JWKS (stored, so it works offline) or a JWKS URL;
- the scopes it may be granted;
- the facilities whose data it may see;
- whether it may only follow the lab referrals it sent (referral-only);
- the token lifetime (default 300 seconds);
- active or not.

The client keeps its private key. The EHR backend has a script that makes a
key pair (`fhir:client:keys`).


#### Getting a token

1. Make a JWT, the **client assertion**, signed with your private key, with
   `RS384` (RSA) or `ES384` (EC):

   | Claim | Value |
   |---|---|
   | `iss`, `sub` | your client id |
   | `aud` | the exact token endpoint URL, `[base]/auth/token` |
   | `exp` | at most 5 minutes after `iat` (or after now) |
   | `jti` | a new random value every time; it can be used only once |

2. `POST [base]/auth/token` with a form body:

   ```
   grant_type=client_credentials
   &client_assertion_type=urn:ietf:params:oauth:client-assertion-type:jwt-bearer
   &client_assertion=[the JWT]
   &scope=system/Patient.read system/Observation.read
   ```

3. The answer:

   ```json
   {"access_token": "...", "token_type": "bearer", "expires_in": 300, "scope": "system/Patient.read system/Observation.read"}
   ```

   The granted scopes are the requested scopes the client is allowed. If
   none is allowed, the answer is `invalid_scope`.

4. Send the token on every FHIR request: `Authorization: Bearer [token]`.
   Ask for a new token when it expires; there is no refresh token.

Errors are OAuth JSON:

| HTTP | `error` | When |
|---|---|---|
| 400 | `unsupported_grant_type` | `grant_type` is not `client_credentials` |
| 400 | `invalid_request` | wrong `client_assertion_type` or no assertion |
| 400 | `invalid_scope` | none of the requested scopes is allowed |
| 401 | `invalid_client` | unknown or inactive client, no key, bad signature, wrong `aud`, assertion too long-lived, no `jti`, `jti` already used |
| 429 | `slow_down` | too many token requests from one address (default 30 a minute) |
| 503 | `temporarily_unavailable` | try again later |

The access token is only valid on the FHIR API of the server that issued it.

### Scopes

Scopes have the form `system/[Type or *].[permissions]`:

- v1: `read` (read and search), `write` (create, update, delete), `*`.
- v2: any of `c`, `r`, `u`, `d`, `s`, for example `system/Patient.rs`.

| Interaction | Needs |
|---|---|
| read | `r` on the type |
| search | `s` on the type |
| `$everything` | `r` on Patient; other types are included only when the token may search them |
| transaction (lab referral) | `c` and `u` on Task, ServiceRequest, Specimen and Patient |
| AuditEvent read and search | `r` / `s` on AuditEvent |

`patient/` and `user/` scopes are not granted to external systems.

### Staff access

Staff use the same API with their EHR login token. They must send the header
`x-facility-id` with the id of one facility they work at (`400` without it).
Their EHR permissions decide what they may do; reading the audit log needs
its own permission.

### Facility scope

- A SMART client sees only the facilities registered for it. `x-facility-id`
  is ignored for clients.
- Staff see only the facility in `x-facility-id`.
- A caller with no facility gets `403`. An empty facility list never means
  "everything".
- A **referral-only** client (a partner facility) can only read and search
  Task, ServiceRequest, DiagnosticReport and Observation, and only sees the
  Tasks it sent. Other searches return an empty Bundle; other reads `404`.

### Audit

Every FHIR request is logged: who (client or staff user), when, what
(interaction, type, id, patient, query), from which address, and the result.
The log is kept 365 days by default (configurable per deployment).

The log is served as [AuditEvent](AuditEvent-1024.html):

```
GET [base]/AuditEvent?patient=Patient/[id]&date=ge2026-03-01
```

Search parameters: `date`, `patient`, `agent` (client id or staff user id).
An AuditEvent has:

- `type` = DICOM `110100` (Application Activity), `subtype` = the REST
  interaction (`read`, `search-type`, `operation` for `$everything`, ...);
- `recorded`, `outcome` (0 success, 4 minor failure, 8 serious failure),
  `outcomeDesc` = `HTTP [status]`;
- one agent: the SMART client (by identifier `[base]/smart-clients|[client id]`)
  or the staff user (as a Practitioner, or by display);
- entities: the resource, the patient, and the query (base64).

AuditEvent has no profile in this guide.
