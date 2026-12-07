// The identifier systems the EHR uses. A value is unique only within its
// system, so receivers always match on system and value together.
// The URLs below repeat the canonical base of sushi-config.yaml.

Instance: national-id
InstanceOf: NamingSystem
Usage: #definition
Title: "National ID (placeholder)"
* name = "HispEhrNationalIdPlaceholder"
* status = #active
* kind = #identifier
* date = "2026-12-07"
* publisher = "HISP Rwanda"
* description = "Default system for national identity numbers. It is only a placeholder: each country's national ID authority owns its own system, and a deployment sets it with NATIONAL_ID_SYSTEM. Receivers must use the system the EHR actually sends."
* type = $v2-0203#NI
* uniqueId[0].type = #uri
* uniqueId[0].value = "https://fhir.hisprwanda.org/ehr/sid/national-id"
* uniqueId[0].preferred = true

Instance: facility-code
InstanceOf: NamingSystem
Usage: #definition
Title: "EHR facility code"
* name = "HispEhrFacilityCode"
* status = #active
* kind = #identifier
* date = "2026-12-07"
* publisher = "HISP Rwanda"
* description = "The facility code used inside the EHR (health_facility.code). Sent in Organization.identifier (use usual) and accepted as a Task owner in lab referrals."
* uniqueId[0].type = #uri
* uniqueId[0].value = "https://fhir.hisprwanda.org/ehr/sid/facility-code"
* uniqueId[0].preferred = true

Instance: national-facility-id
InstanceOf: NamingSystem
Usage: #definition
Title: "National facility id"
* name = "HispEhrNationalFacilityId"
* status = #active
* kind = #identifier
* date = "2026-12-07"
* publisher = "HISP Rwanda"
* description = "The facility's id in the national facility registry (health_facility.nationalFacilityId). Sent in Organization.identifier (use official) and used to address lab referrals. Today this system is fixed in the EHR's namespace; making it configurable per country is planned."
* uniqueId[0].type = #uri
* uniqueId[0].value = "https://fhir.hisprwanda.org/ehr/sid/national-facility-id"
* uniqueId[0].preferred = true

Instance: practitioner-licence
InstanceOf: NamingSystem
Usage: #definition
Title: "Practitioner licence number (default)"
* name = "HispEhrPractitionerLicence"
* status = #active
* kind = #identifier
* date = "2026-12-07"
* publisher = "HISP Rwanda"
* description = "Default system for provider licence numbers, used only when the provider record has no licenseSystem of the issuing body. When the licensing body has its own system, the EHR sends that one."
* type = $v2-0203#MD
* uniqueId[0].type = #uri
* uniqueId[0].value = "https://fhir.hisprwanda.org/ehr/sid/practitioner-licence"
* uniqueId[0].preferred = true

Instance: deployment-identifiers
InstanceOf: NamingSystem
Usage: #definition
Title: "Identifiers local to one EHR deployment"
* name = "HispEhrDeploymentIdentifiers"
* status = #active
* kind = #identifier
* date = "2026-12-07"
* publisher = "HISP Rwanda"
* description = """Ids that only mean something inside one EHR deployment use the system https://fhir.hisprwanda.org/ehr/sid/deployment/{deploymentId}/{kind}. deploymentId is the deployment's FHIR_DEPLOYMENT_ID (^[a-z0-9-]{3,40}$): the name of the database the records come from, the same forever for one database and different for every other database, including test copies.

kind is one of:
- source identifiers (the EHR uid of a resource): patient, organization, facility, department, ward, practitioner, practitioner-role, visit, encounter, condition, allergy, observation, order, specimen, lab-report, prescription-item, dispense-line, immunization, task;
- other business identifiers: requisition (ServiceRequest.requisition), accession (Specimen.accessionIdentifier), prescription (MedicationRequest.groupIdentifier);
- person identifier types that have no system of their own: the identifier type code in lower case, for example mrn, passport, insurance_card. A deployment can add types."""
* uniqueId[0].type = #uri
* uniqueId[0].value = "https://fhir.hisprwanda.org/ehr/sid/deployment"
* uniqueId[0].preferred = true
