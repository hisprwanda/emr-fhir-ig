> **Not live.** The client registry lookup is behind a switch and is off by
> default. It is described here so registries can prepare.

A **client registry** (or master patient index) is a FHIR server that knows
people by their national id. When it is on, the EHR asks it for a person's
details when it receives a [lab referral](lab-referral.html) for a patient it
does not know, and staff can look a person up.

### How it works

- Settings: `CLIENT_REGISTRY_MODE` = `disabled` (default) or `fhir`;
  `CLIENT_REGISTRY_TARGET` = the code of a configured FHIR target (its base
  URL and authentication).
- The lookup:

  ```
  GET [registry base]/Patient?identifier=[national id system]|[value]
  ```

- No match: the EHR goes on without it. More than one match: the EHR treats
  it as an error and does not guess. One match: the EHR uses its name,
  gender, birth date, phones and address to fill in what the sender left out.
- If the registry is down, a referral is still processed.

### What the registry must support

- `GET Patient?identifier=system|value`, returning a `searchset` Bundle.
- FHIR R4 JSON.
- One of the authentications listed in
  [Push exchange](push.html#what-the-receiving-server-must-support).
