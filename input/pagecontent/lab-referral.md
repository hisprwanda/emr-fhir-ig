A **lab referral** sends a lab request from one facility (A) to the
laboratory of another facility (B), and brings the results back. Both
facilities run the EHR, or B runs any FHIR server that follows this page.

### Sequence

```
 Facility A (sender)                                     Facility B (receiver)
 -------------------                                     ---------------------
 staff refer a lab request
   |
   |  1. POST [B base]  (transaction: Patient, Organization A,
   |     ServiceRequests, Specimens, Task status=requested,
   |     owner = B by identifier)
   |----------------------------------------------------->|
   |                                                       | find facility B from the owner
   |                                                       | same sender + same Task identifier?
   |                                                       |   -> answer as the first time
   |                                                       | map the tests, find or register
   |                                                       | the patient, create the lab request
   |  2. transaction-response: Task entry "201 Created",   |
   |     location Task/[id at B]                           |
   |<-----------------------------------------------------|
   |                                                       |
   |  3. every 5 min: GET [B base]/Task/[id]               |
   |----------------------------------------------------->|
   |     Task: accepted / in-progress / rejected / ...     |
   |<-----------------------------------------------------|
   |                       ...                             | B's lab works; results approved
   |  4. GET Task/[id] -> completed, output = reports      |
   |     and results                                       |
   |  5. GET DiagnosticReport/..., Observation/...,        |
   |     ServiceRequest/... (basedOn)                      |
   |----------------------------------------------------->|
   |<-----------------------------------------------------|
 results entered on A's orders
 (A's staff still verify them)
```

Facility A always opens the connection, so B may be behind a firewall or NAT
only if A can reach B's server.

### 1. The referral transaction

A sends one `transaction` Bundle to B's base
([example](Bundle-lab-referral.html)), in the same form as the
[push exchange](push.html) (conditional `PUT`s, `urn:uuid` references):

| Resource | Rules |
|---|---|
| [Task](StructureDefinition-hisp-ehr-task.html) | exactly one with `intent = order`; `status = requested`; `code = fulfill`; an **identifier** (A's source identifier, kind `task`); `basedOn` the ServiceRequests; `for` the Patient; `requester` A's Organization; `owner` = B, as a logical reference: `{"type": "Organization", "identifier": {...}, "display": ...}` |
| Patient | the patient, with all identifiers (B uses them to find the patient) |
| Organization | A, with its facility code and national facility id |
| ServiceRequest | one per ordered test, without `encounter` |
| Specimen | the samples of the ServiceRequests |

**The owner** identifies B by its national facility id
(`https://fhir.hisprwanda.org/ehr/sid/national-facility-id`) or its facility
code (`https://fhir.hisprwanda.org/ehr/sid/facility-code`). A value without a
system is tried as both.

B checks the bundle. It is refused with `422` (an OperationOutcome) when:
there is not exactly one Task with intent `order`; the Task has no
identifier; there is no ServiceRequest; there is no Patient; or the owner
does not name a facility of B. A caller that may not send to that facility
gets `403`.

The token needs `c` and `u` on Task, ServiceRequest, Specimen and Patient
(see [Security](security.html#scopes)). A partner facility's client is
usually **referral-only**: it can then read only its own Tasks and their
results.

### 2. B's answer

B always answers with a `transaction-response` that has one entry per
request entry:

- the Task entry: `201 Created`, `location: Task/[B's Task id]/_history/1`;
- every other entry: `200 OK` with no location.

**A rejected referral is also `201 Created`.** B created a Task with status
`rejected`; A finds out by reading it.
Examples: [accepted](Bundle-lab-referral-accepted.html),
[rejected](Bundle-lab-referral-rejected.html).

**Idempotency.** B remembers the sender and the Task identifier
(`system|value`). Sending the same Task again returns the same answer and the
same Task id; nothing is created twice. If A's send failed (for example a
network error), A sends again with the same Task identifier.

### 3. Task status

B serves its own [Task](StructureDefinition-hisp-ehr-task.html)
([accepted and completed example](Task-Tsk00000001.html),
[rejected example](Task-Tsk00000002.html)):

| State of the lab request at B | `Task.status` |
|---|---|
| the referral was rejected | `rejected`, with the reasons in `statusReason.text` |
| cancelled | `cancelled` |
| requested, no test started | `accepted` |
| a test started or a result entered; in progress | `in-progress` |
| verified, approved or completed | `completed` |

When a referral has more than one lab request, the least advanced one
decides. B's Task also has A's identifier (`use = official`),
`lastModified`, and `owner` = B's Organization.

**Reasons for rejection:**

- B is not set up for lab referrals;
- an ordered test has no matching test at B (B tries the standard codes
  first, LOINC first, then the local code);
- the patient cannot be found or registered;
- the lab request cannot be created.

**Finding the patient at B:** the national id first (also through the
client registry, when it is on), then every identifier whose system B knows.
If there is no match, B registers a new patient and keeps A's identifiers, so
the next referral of the same person finds them.

### 4. Results

A reads each open Task every 5 minutes (configurable). When it is
`completed`, `Task.output` lists the results:

```json
"output": [
  { "type": { "text": "report" }, "valueReference": { "reference": "DiagnosticReport/Ord00000001" } },
  { "type": { "text": "result" }, "valueReference": { "reference": "Observation/Obs00000007" } }
]
```

A reads these, their `result` and `hasMember` references, and the
ServiceRequests they are `basedOn`. A matches each result to its own order by
the test codes and enters it as a result to verify. Results are imported only
once.

### Searching Tasks

`GET [base]/Task?identifier=[system]|[value]` finds B's Task by A's Task
identifier; a value without a system matches any system. `status` is also
supported.
