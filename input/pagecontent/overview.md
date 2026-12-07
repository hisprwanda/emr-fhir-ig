### The parts

```
          External systems                          Staff (EHR web app)
   (national server, partner facility,                       |
         registry, data warehouse)                           |
                 |   HTTPS: SMART token / FHIR JSON          |  EHR login + x-facility-id
                 v                                           v
         +-------------------------------------------------------------+
         |  Gateway: the only HTTP entry point, under [base] = .../fhir |
         |  checks the token, the scopes and the facility, logs every   |
         |  request (AuditEvent)                                        |
         +-------------------------------------------------------------+
                 |   internal messages
                 v
         +-------------------------------------------------------------+
         |  FHIR service                                                |
         |  - maps EHR records to FHIR (one mapper per resource type)   |
         |  - read, search, $everything                                 |
         |  - push exchange: change scanner, outbox, delivery worker    |
         |  - lab referrals: send, receive, poll for results            |
         |  - client registry lookup (switched off by default)          |
         +-------------------------------------------------------------+
                 |  read-only database access          |  outbox, referrals, audit
                 v                                     v
         +-------------------------------------------------------------+
         |  EHR database (one per deployment)                           |
         +-------------------------------------------------------------+
```

- **Gateway.** Every FHIR request comes in here. It checks the bearer token,
  the scopes and the facility scope, and writes an audit record. The FHIR
  service trusts only what the gateway passes on.
- **FHIR service.** It reads the EHR database through a **read-only**
  connection and turns rows into FHIR resources with pure mappers. It never
  changes clinical data through FHIR, except when it receives a lab referral,
  which it hands to the clinical service.
- **Database.** One per deployment. A deployment may serve one facility (a
  self-hosted site) or many (a cloud instance).

### The data flows

| Flow | Direction | How | Page |
|---|---|---|---|
| Read and search | others → EHR | `GET` with a SMART token | [API](api.html) |
| Patient's record | others → EHR | `Patient/$everything` | [API](api.html#patienteverything) |
| Push exchange | EHR → national or other server | transaction of conditional `PUT`s | [Push exchange](push.html) |
| Lab referral | facility A → facility B | transaction with a Task; A reads the Task back | [Lab referral](lab-referral.html) |
| Client registry lookup | EHR → registry | `GET Patient?identifier=` | [Client registry](client-registry.html) |

### What the EHR does not do (yet)

- No create, update or delete through the API, except the lab referral
  transaction.
- No subscriptions, no bulk export (`$export`), no SMART App Launch for
  user-facing apps.
- No XML.
