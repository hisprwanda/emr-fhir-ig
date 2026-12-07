// Rules shared by the profiles.

// Every resource the EHR sends claims its profile and carries its source
// identifier: the EHR uid in a system of the deployment it comes from.
RuleSet: EhrResource
* meta 1..1 MS
* meta.profile 1..* MS
* meta.lastUpdated MS
* identifier 1..* MS
* identifier ^slicing.discriminator.type = #value
* identifier ^slicing.discriminator.path = "use"
* identifier ^slicing.rules = #open
* identifier ^slicing.description = "Sliced by use. The source identifier is always use = secondary."
* identifier contains source 1..1 MS
* identifier[source] ^short = "The EHR uid, in the system of the deployment it comes from"
* identifier[source] ^definition = "The EHR's own id of the record, in the deployment-scoped system {canonical}/sid/deployment/{deploymentId}/{kind}. Receivers use it for conditional updates (PUT Type?identifier=system|value)."
* identifier[source].use 1..1 MS
* identifier[source].use = #secondary
* identifier[source].system 1..1 MS
* identifier[source].value 1..1 MS
* identifier[source] obeys hisp-ehr-source-identifier

// A coded element made from a concept of the EHR dictionary: standard codings
// first, then exactly one coding in the local concept system. text is the
// concept name.
RuleSet: LocalConceptCoding(path, min)
* {path}.coding MS
* {path}.coding ^slicing.discriminator.type = #value
* {path}.coding ^slicing.discriminator.path = "system"
* {path}.coding ^slicing.rules = #open
* {path}.coding ^slicing.description = "Standard codings (LOINC, ICD-11, ATC, SNOMED CT, ...) come first; the local coding is always last."
* {path}.coding contains local {min}..1 MS
* {path}.coding[local] ^short = "The concept code of the EHR dictionary"
* {path}.coding[local].system 1..1
* {path}.coding[local].system = Canonical(HispEhrLocalConcept)
* {path}.coding[local].code 1..1
* {path}.text MS

Invariant: hisp-ehr-source-identifier
Description: "The source identifier system is a deployment-scoped system: {canonical}/sid/deployment/{deploymentId}/{kind}."
Expression: "system.contains('/sid/deployment/')"
Severity: #error
