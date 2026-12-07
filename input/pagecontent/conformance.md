What a system must do to exchange data with the EHR.

### A system that receives data from the EHR

- **SHALL** match records by identifier `system` + `value`, never by value
  alone, and never by the EHR's FHIR `id`.
- **SHALL** accept the [push transaction](push.html#what-the-receiving-server-must-support):
  conditional `PUT` on the source identifier, `urn:uuid` references.
- **SHALL** accept elements it does not use without failing.
- **SHALL** keep the local concept coding when it stores a CodeableConcept.
- **SHOULD** store or show every Must Support element.
- **SHOULD NOT** reject a resource because a CodeableConcept has no standard
  coding.
- **SHALL** treat two blood pressure panels as one measurement only if it
  wants to; each panel is valid alone
  (see [Terminology](terminology.html#vital-signs)).

### A system that reads from the EHR

- **SHALL** get a token with SMART Backend Services ([Security](security.html)).
- **SHALL** follow `Bundle.link` `next` to page, and not ask for more than
  100 per page.
- **SHALL** expect only the facilities it is registered for.
- **SHOULD** use `_lastUpdated` (or `_since` with `$everything`) to fetch only
  changes.

### A system that sends lab referrals to the EHR

- **SHALL** send one transaction as described in
  [Lab referral](lab-referral.html#1-the-referral-transaction).
- **SHALL** give the Task a stable identifier, and send the **same**
  identifier when it sends again.
- **SHALL** read the Task to know whether it was accepted; a `201` does not
  mean accepted.
- **SHOULD** poll no more often than every few minutes.

### What the EHR guarantees

- Every resource claims its profile and has a source identifier.
- Sending the same push twice changes nothing.
- A patient's changes are pushed in order.
- No reference in a push points at something the receiver does not get.
