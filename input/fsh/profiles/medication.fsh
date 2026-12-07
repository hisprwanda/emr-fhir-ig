Profile: HispEhrMedicationRequest
Parent: MedicationRequest
Id: hisp-ehr-medication-request
Title: "HISP EHR MedicationRequest"
Description: "A prescription item. The medicine is a CodeableConcept: the drug concept's codings (ATC first, then the local code) when the drug is coded, else text only."
* ^status = #draft
* insert EhrResource
* identifier[source] ^short = "EHR uid; kind prescription-item"
* status MS
* status from HispEhrMedicationRequestStatus (required)
* intent MS
* intent = #order
* priority MS
* medication[x] only CodeableConcept
* medication[x] MS
* insert LocalConceptCoding(medicationCodeableConcept, 0)
* subject MS
* subject only Reference(HispEhrPatient)
* encounter MS
* encounter only Reference(HispEhrEncounter)
* authoredOn MS
* requester MS
* requester only Reference(HispEhrPractitioner)
* reasonReference MS
* reasonReference only Reference(HispEhrCondition)
* groupIdentifier MS
* groupIdentifier ^short = "Prescription reference number, in the deployment-scoped system kind prescription"
* dosageInstruction 0..1 MS
* dosageInstruction.text MS
* dosageInstruction.patientInstruction MS
* dosageInstruction.timing MS
* dosageInstruction.asNeeded[x] MS
* dosageInstruction.route MS
* dosageInstruction.doseAndRate MS
* dispenseRequest MS
* dispenseRequest.quantity MS
* dispenseRequest.numberOfRepeatsAllowed MS

Profile: HispEhrMedicationDispense
Parent: MedicationDispense
Id: hisp-ehr-medication-dispense
Title: "HISP EHR MedicationDispense"
Description: "One dispensed line. A voided line is entered-in-error."
* ^status = #draft
* insert EhrResource
* identifier[source] ^short = "EHR uid; kind dispense-line"
* status MS
* status from HispEhrMedicationDispenseStatus (required)
* medication[x] only CodeableConcept
* medication[x] MS
* insert LocalConceptCoding(medicationCodeableConcept, 0)
* subject 1..1 MS
* subject only Reference(HispEhrPatient)
* context MS
* context only Reference(HispEhrEncounter)
* performer MS
* performer.actor only Reference(HispEhrPractitioner)
* authorizingPrescription MS
* authorizingPrescription only Reference(HispEhrMedicationRequest)
* quantity MS
* whenHandedOver MS
* dosageInstruction MS
* dosageInstruction.text MS

Profile: HispEhrImmunization
Parent: Immunization
Id: hisp-ehr-immunization
Title: "HISP EHR Immunization"
Description: "A vaccination given, not done, refused, or recorded from history. Scheduled and cancelled doses are not sent."
* ^status = #draft
* insert EhrResource
* status MS
* statusReason MS
* statusReason ^short = "Not done or refused: the reason, as text"
* vaccineCode MS
* vaccineCode.coding MS
* vaccineCode.coding ^slicing.discriminator.type = #value
* vaccineCode.coding ^slicing.discriminator.path = "system"
* vaccineCode.coding ^slicing.rules = #open
* vaccineCode.coding contains local 0..1 MS and vaccine 0..1 MS
* vaccineCode.coding[local].system = Canonical(HispEhrLocalConcept)
* vaccineCode.coding[local].code 1..1
* vaccineCode.coding[vaccine].system = Canonical(HispEhrVaccine)
* vaccineCode.coding[vaccine].code 1..1
* vaccineCode.text 1..1 MS
* vaccineCode.text ^short = "The vaccine name"
* patient MS
* patient only Reference(HispEhrPatient)
* encounter MS
* encounter only Reference(HispEhrEncounter)
* occurrence[x] MS
* occurrence[x] ^short = "The vaccination date, or the string \"unknown\""
* primarySource MS
* primarySource ^short = "false for a historical record"
* reportOrigin MS
* location MS
* manufacturer MS
* lotNumber MS
* expirationDate MS
* site MS
* route MS
* doseQuantity MS
* performer MS
* performer.actor only Reference(HispEhrPractitioner)
* note MS
* reaction MS
* reaction ^short = "reported true only; the reaction text is in a note"
* protocolApplied MS
* protocolApplied.doseNumber[x] only positiveInt
