### About this guide

**HISP EHR** is an open-source electronic health record (EHR) made by
[HISP Rwanda](https://www.hisprwanda.org). Hospitals and health centres in
several countries use it. Its backend serves a **FHIR R4 API** and exchanges
data with other FHIR servers.

This Implementation Guide (IG) is the public contract for that API:

- what the EHR **sends** (the [profiles](profiles.html));
- what it **accepts** (lab referrals, see [Lab referral](lab-referral.html));
- which **codes** and **identifiers** it uses
  ([Terminology](terminology.html), [Identifiers](identifiers.html));
- how other systems **talk to it** ([API](api.html), [Security](security.html)).

> **Status: draft.** This guide is being written while the FHIR API is in
> development. It describes the backend as it is today. Names, including the
> canonical URL `https://fhir.hisprwanda.org/ehr`, may still change before
> the API goes live.

### One guide for every country and every brand

The EHR is the same product everywhere. Some deployments carry a local brand
name; they all follow this same guide. What a country owns (its national id
system, its facility registry, its address levels, its own national profiles)
is set per deployment. See [Country adaptation](country-adaptation.html).

### Who this guide is for

- Developers of systems that **receive** data from the EHR: national health
  information exchanges, registries, data warehouses.
- Developers of systems that **send** data to the EHR or read from it:
  other EHRs, laboratory systems, partner facilities.
- People who **deploy** the EHR and connect it to national systems.

### How to read it

1. [Overview](overview.html): the parts of the system and the data flows.
2. [Identifiers](identifiers.html) and [Terminology](terminology.html): how
   records and codes are named. Read these before the profiles.
3. [Profiles](profiles.html): one page per resource type.
4. [API](api.html) and [Security](security.html): how to call the server.
5. Workflows: [Push exchange](push.html), [Lab referral](lab-referral.html),
   [Client registry](client-registry.html).
6. [Conformance expectations](conformance.html): what your system must do.

[Glossary](glossary.html) · [Downloads](downloads.html) · [Change log](changes.html)

### Conventions

- "**Must Support**" (MS) on an element means: the EHR fills it whenever it
  has the data. A receiver must be able to store or show it. A missing MS
  element means the EHR had no data.
- `[base]` is the FHIR base URL of one deployment's server, for example
  `https://ehr.demo-hospital.test/fhir`.
- All examples are made-up data. Any likeness to a real person or facility
  is an accident.

### Dependencies

{% include dependency-table.xhtml %}

### Intellectual property

{% include ip-statements.xhtml %}
