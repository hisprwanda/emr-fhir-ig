Extension: HispEhrConditionCaseStatusExtension
Id: condition-case-status
Title: "HISP EHR diagnosis case status"
Description: "Whether the diagnosis is a new or an old case (caseStatus), and its chronicity. Sent only when the EHR has either value."
* ^status = #active
* ^experimental = false
* ^context.type = #element
* ^context.expression = "Condition"
* extension contains caseStatus 0..1 MS and chronicity 0..1 MS
* extension[caseStatus] ^short = "New or old case"
* extension[caseStatus].value[x] only code
* extension[caseStatus].valueCode from HispEhrConditionCaseStatusVS (required)
* extension[chronicity] ^short = "New, existing or chronic"
* extension[chronicity].value[x] only code
* extension[chronicity].valueCode from HispEhrConditionChronicityVS (required)
