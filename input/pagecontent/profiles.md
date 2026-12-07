The EHR claims one of these profiles in `meta.profile` of every resource it
sends. Each profile marks as **Must Support** the elements the EHR fills when
it has the data.

| Resource | Profile | Made from |
|---|---|---|
| Patient | [HispEhrPatient](StructureDefinition-hisp-ehr-patient.html) | a person registered at a facility |
| Organization | [HispEhrOrganization](StructureDefinition-hisp-ehr-organization.html) | a facility |
| Location | [HispEhrLocation](StructureDefinition-hisp-ehr-location.html) | a facility, a department or a ward |
| Practitioner | [HispEhrPractitioner](StructureDefinition-hisp-ehr-practitioner.html) | a provider |
| PractitionerRole | [HispEhrPractitionerRole](StructureDefinition-hisp-ehr-practitioner-role.html) | a provider at a facility |
| Encounter | [HispEhrEncounter](StructureDefinition-hisp-ehr-encounter.html) | a visit, or an encounter inside a visit |
| Condition | [HispEhrCondition](StructureDefinition-hisp-ehr-condition.html) | a diagnosis |
| AllergyIntolerance | [HispEhrAllergyIntolerance](StructureDefinition-hisp-ehr-allergy-intolerance.html) | an allergy |
| Observation | [HispEhrObservation](StructureDefinition-hisp-ehr-observation.html) | an observation or a lab result |
| ServiceRequest | [HispEhrServiceRequest](StructureDefinition-hisp-ehr-service-request.html) | a lab order |
| Specimen | [HispEhrSpecimen](StructureDefinition-hisp-ehr-specimen.html) | a sample |
| DiagnosticReport | [HispEhrDiagnosticReport](StructureDefinition-hisp-ehr-diagnostic-report.html) | a lab order with results |
| MedicationRequest | [HispEhrMedicationRequest](StructureDefinition-hisp-ehr-medication-request.html) | a prescription line |
| MedicationDispense | [HispEhrMedicationDispense](StructureDefinition-hisp-ehr-medication-dispense.html) | a dispense line |
| Immunization | [HispEhrImmunization](StructureDefinition-hisp-ehr-immunization.html) | a vaccination |
| Task | [HispEhrTask](StructureDefinition-hisp-ehr-task.html) | a lab referral |

Every profile requires:

- `meta.profile` (this profile) and `meta.lastUpdated`;
- the [source identifier](identifiers.html#the-source-identifier):
  `use = secondary`, in a deployment-scoped system.

AuditEvent, Bundle and OperationOutcome have no profile; see
[API](api.html) and [Security](security.html#audit).

The extension [condition-case-status](StructureDefinition-condition-case-status.html)
carries whether a diagnosis is a new or an old case, and its chronicity.
