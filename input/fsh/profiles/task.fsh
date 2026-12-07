Profile: HispEhrTask
Parent: Task
Id: hisp-ehr-task
Title: "HISP EHR lab referral Task"
Description: """A lab referral between two facilities.

The sending facility creates the Task at the receiving facility in one transaction, with the Patient, the ServiceRequests and the Specimens. It sends status requested and names the receiving facility in owner by identifier (a logical reference).

The receiving facility serves its own Task: status accepted, rejected, in-progress, completed or cancelled, the sender's Task identifier (use official), and, once completed, outputs that point to the DiagnosticReports and Observations of the results. A Task rejected before anything was created has no basedOn and no for."""
* ^status = #draft
* insert EhrResource
* identifier[source] ^short = "EHR uid of the Task at the facility that serves it; kind task"
* identifier contains senderIdentifier 0..1 MS
* identifier[senderIdentifier] ^short = "Received Tasks only: the sending facility's Task identifier"
* identifier[senderIdentifier].use = #official
* identifier[senderIdentifier].value 1..1
* basedOn MS
* basedOn only Reference(HispEhrServiceRequest)
* basedOn ^short = "The lab orders of the referral"
* status MS
* status from HispEhrReferralTaskStatus (required)
* statusReason MS
* statusReason ^short = "Why the referral was rejected, as text"
* businessStatus MS
* businessStatus ^short = "Sent Tasks only: text \"sent\""
* intent MS
* intent = #order
* code 1..1 MS
* code = $task-code#fulfill
* focus MS
* focus only Reference(HispEhrServiceRequest)
* focus ^short = "The first lab order"
* for MS
* for only Reference(HispEhrPatient)
* authoredOn 1..1 MS
* lastModified MS
* requester 1..1 MS
* requester only Reference(HispEhrOrganization)
* requester ^short = "The sending facility"
* owner 1..1 MS
* owner only Reference(HispEhrOrganization)
* owner ^short = "The receiving facility; in a sent Task, a logical reference by national facility id or facility code"
* owner.identifier MS
* output MS
* output ^short = "Completed Tasks only: the lab reports and results"
* output.type MS
* output.type ^short = "Text report or result"
* output.value[x] only Reference(HispEhrDiagnosticReport or HispEhrObservation)
