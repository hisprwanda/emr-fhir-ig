// Code systems the EHR owns. The codes of the first three live in each
// deployment's database, so their content is not published here.

CodeSystem: HispEhrLocalConcept
Id: local-concept
Title: "HISP EHR local concept codes"
Description: "The concept codes of an EHR concept dictionary (concept.code). Every coded element made from a concept carries one coding in this system, after any standard coding (LOINC, ICD-11, ATC, SNOMED CT), so the local meaning is never lost. Codes are defined by each deployment: a code is only meaningful together with the deployment that sent it."
* ^status = #active
* ^experimental = false
* ^content = #not-present
* ^caseSensitive = true

CodeSystem: HispEhrWhoEml
Id: who-eml
Title: "HISP EHR WHO Essential Medicines List codes"
Description: "The WHO Essential Medicines List codes the EHR seeds for medicines and their sections. Drug codes that are ATC codes are also sent in the ATC system (http://www.whocc.no/atc)."
* ^status = #active
* ^experimental = false
* ^content = #not-present
* ^caseSensitive = true

CodeSystem: HispEhrVaccine
Id: vaccine
Title: "HISP EHR vaccine codes"
Description: "The codes of the EHR vaccine list (vaccine.code). Sent in Immunization.vaccineCode next to the vaccine concept's codings. Codes are defined by each deployment."
* ^status = #active
* ^experimental = false
* ^content = #not-present
* ^caseSensitive = true

CodeSystem: HispEhrConditionCaseStatus
Id: condition-case-status
Title: "HISP EHR diagnosis case status"
Description: "Whether a diagnosis is a new case or an old case, as recorded in the EHR."
* ^status = #active
* ^experimental = false
* ^caseSensitive = true
* #NEW_CASE "New case" "The first time this diagnosis is recorded for this episode."
* #OLD_CASE "Old case" "The diagnosis was already known (a follow-up of an earlier case)."

CodeSystem: HispEhrConditionChronicity
Id: condition-chronicity
Title: "HISP EHR diagnosis chronicity"
Description: "The chronicity of a diagnosis, as recorded in the EHR."
* ^status = #active
* ^experimental = false
* ^caseSensitive = true
* #NEW "New" "A new condition."
* #EXISTING "Existing" "A condition that was already present."
* #CHRONIC "Chronic" "A long-term condition."
