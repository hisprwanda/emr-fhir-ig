// Value sets for the codes the EHR uses. Most are subsets of the base FHIR
// value sets: the EHR never sends the other codes.

ValueSet: HispEhrConditionCodes
Id: condition-codes
Title: "HISP EHR diagnosis codes"
Description: "Diagnosis codes: ICD-11 MMS, and the local concept code that is always sent with it. Other mapped systems may also appear (the binding is extensible)."
* ^status = #active
* ^experimental = false
* include codes from system $icd11
* include codes from system HispEhrLocalConcept

ValueSet: HispEhrConditionCaseStatusVS
Id: condition-case-status
Title: "HISP EHR diagnosis case status"
Description: "All codes of the diagnosis case status code system."
* ^status = #active
* ^experimental = false
* include codes from system HispEhrConditionCaseStatus

ValueSet: HispEhrConditionChronicityVS
Id: condition-chronicity
Title: "HISP EHR diagnosis chronicity"
Description: "All codes of the diagnosis chronicity code system."
* ^status = #active
* ^experimental = false
* include codes from system HispEhrConditionChronicity

ValueSet: HispEhrConditionVerificationStatus
Id: condition-verification-status
Title: "HISP EHR diagnosis verification status"
Description: "The verification statuses the EHR sends: confirmed, or refuted for a ruled-out diagnosis."
* ^status = #active
* ^experimental = false
* $condition-ver-status#confirmed "Confirmed"
* $condition-ver-status#refuted "Refuted"

ValueSet: HispEhrEncounterStatus
Id: encounter-status
Title: "HISP EHR encounter status"
Description: "The encounter statuses the EHR sends."
* ^status = #active
* ^experimental = false
* $encounter-status#in-progress "In Progress"
* $encounter-status#finished "Finished"

ValueSet: HispEhrEncounterClass
Id: encounter-class
Title: "HISP EHR encounter class"
Description: "Inpatient or ambulatory."
* ^status = #active
* ^experimental = false
* $v3-ActCode#IMP "inpatient encounter"
* $v3-ActCode#AMB "ambulatory"

ValueSet: HispEhrObservationStatus
Id: observation-status
Title: "HISP EHR observation status"
Description: "The observation statuses the EHR sends."
* ^status = #active
* ^experimental = false
* $observation-status#preliminary "Preliminary"
* $observation-status#final "Final"
* $observation-status#cancelled "Cancelled"

ValueSet: HispEhrObservationCategory
Id: observation-category
Title: "HISP EHR observation category"
Description: "Lab results, vital signs, and form answers (survey)."
* ^status = #active
* ^experimental = false
* $obs-category#laboratory "Laboratory"
* $obs-category#vital-signs "Vital Signs"
* $obs-category#survey "Survey"

ValueSet: HispEhrServiceRequestStatus
Id: service-request-status
Title: "HISP EHR lab order status"
Description: "The lab order statuses the EHR sends."
* ^status = #active
* ^experimental = false
* $request-status#active "Active"
* $request-status#completed "Completed"
* $request-status#revoked "Revoked"
* $request-status#unknown "Unknown"

ValueSet: HispEhrDiagnosticReportStatus
Id: diagnostic-report-status
Title: "HISP EHR lab report status"
Description: "The lab report statuses the EHR sends."
* ^status = #active
* ^experimental = false
* $diagnostic-report-status#preliminary "Preliminary"
* $diagnostic-report-status#final "Final"
* $diagnostic-report-status#unknown "Unknown"

ValueSet: HispEhrSpecimenStatus
Id: specimen-status
Title: "HISP EHR specimen status"
Description: "The specimen statuses the EHR sends."
* ^status = #active
* ^experimental = false
* $specimen-status#available "Available"
* $specimen-status#unsatisfactory "Unsatisfactory"

ValueSet: HispEhrMedicationRequestStatus
Id: medication-request-status
Title: "HISP EHR prescription status"
Description: "The prescription statuses the EHR sends."
* ^status = #active
* ^experimental = false
* $medicationrequest-status#active "Active"
* $medicationrequest-status#completed "Completed"
* $medicationrequest-status#on-hold "On Hold"
* $medicationrequest-status#cancelled "Cancelled"
* $medicationrequest-status#unknown "Unknown"

ValueSet: HispEhrMedicationDispenseStatus
Id: medication-dispense-status
Title: "HISP EHR dispense status"
Description: "The dispense statuses the EHR sends."
* ^status = #active
* ^experimental = false
* $medicationdispense-status#completed "Completed"
* $medicationdispense-status#entered-in-error "Entered in Error"

ValueSet: HispEhrReferralTaskStatus
Id: referral-task-status
Title: "HISP EHR lab referral status"
Description: "The Task statuses of a lab referral. The sending facility creates the Task as requested; the receiving facility then serves accepted, rejected, in-progress, completed or cancelled."
* ^status = #active
* ^experimental = false
* $task-status#requested "Requested"
* $task-status#accepted "Accepted"
* $task-status#rejected "Rejected"
* $task-status#in-progress "In Progress"
* $task-status#completed "Completed"
* $task-status#cancelled "Cancelled"
