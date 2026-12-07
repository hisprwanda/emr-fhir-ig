Profile: HispEhrServiceRequest
Parent: ServiceRequest
Id: hisp-ehr-service-request
Title: "HISP EHR ServiceRequest"
Description: "A lab order."
* ^status = #draft
* insert EhrResource
* identifier[source] ^short = "EHR uid; kind order"
* requisition MS
* requisition ^short = "Requisition code, in the deployment-scoped system kind requisition"
* status MS
* status from HispEhrServiceRequestStatus (required)
* intent MS
* intent = #order
* category 1..1 MS
* category = $sct#108252007 "Laboratory procedure"
* code 1..1 MS
* insert LocalConceptCoding(code, 1)
* subject MS
* subject only Reference(HispEhrPatient)
* encounter MS
* encounter only Reference(HispEhrEncounter)
* encounter ^short = "Not sent in a lab referral"
* authoredOn MS
* requester MS
* requester only Reference(HispEhrPractitioner)
* specimen MS
* specimen only Reference(HispEhrSpecimen)

Profile: HispEhrSpecimen
Parent: Specimen
Id: hisp-ehr-specimen
Title: "HISP EHR Specimen"
Description: "A lab sample."
* ^status = #draft
* insert EhrResource
* accessionIdentifier MS
* accessionIdentifier ^short = "Accession number, in the deployment-scoped system kind accession"
* status MS
* status from HispEhrSpecimenStatus (required)
* type MS
* type ^short = "Specimen type, as text"
* subject MS
* subject only Reference(HispEhrPatient)
* request MS
* request only Reference(HispEhrServiceRequest)
* collection MS
* collection.collected[x] only dateTime
* collection.collected[x] MS
* collection.collector MS
* collection.collector only Reference(HispEhrPractitioner)

Profile: HispEhrDiagnosticReport
Parent: DiagnosticReport
Id: hisp-ehr-diagnostic-report
Title: "HISP EHR DiagnosticReport"
Description: "The results of a lab order. It has the same id as its ServiceRequest, and exists only once results are entered."
* ^status = #draft
* insert EhrResource
* basedOn 1..1 MS
* basedOn only Reference(HispEhrServiceRequest)
* status MS
* status from HispEhrDiagnosticReportStatus (required)
* category 1..1 MS
* category = $v2-0074#LAB
* code MS
* insert LocalConceptCoding(code, 1)
* subject 1..1 MS
* subject only Reference(HispEhrPatient)
* encounter MS
* encounter only Reference(HispEhrEncounter)
* issued MS
* specimen MS
* specimen only Reference(HispEhrSpecimen)
* result MS
* result only Reference(HispEhrObservation)
