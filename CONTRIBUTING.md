# Contributing

The same rules as the other HISP EHR repositories.

## Working on the IG

Run `make dev` while you edit. It builds the IG once (a few minutes), then
watches your files: save a page, an example or an FSH file, and the site at
http://localhost:8090 is rebuilt in about a minute (refresh the browser).
Another port: `DEV_PORT=9000 make dev`. Stop it with Ctrl+C.

Dev mode uses the IG Publisher's fast mode, which is new and checks less. Run
`make build` (the full build and QA) before you open a pull request. Don't run
`make build` while `make dev` is running: they use the same build folder.

## Branches

`main` is the only long-lived branch. Branch from the latest `main`:

| Prefix | For |
|---|---|
| `feature/` | new profiles, pages, examples |
| `fix/` | corrections |
| `chore/`, `ci/`, `docs/` | maintenance, pipeline, working notes |

Example: `feature/ig-immunization-history`. Keep branches short-lived.

## Commits and pull requests

[Conventional Commits](https://www.conventionalcommits.org/):

```
feat(ig): add the referral task profile
fix(ig): make Patient.birthDate optional
docs(ig): explain the deployment id
ci: cache the FHIR packages
```

- Present tense, no full stop.
- `!` for a breaking change (for example a stricter cardinality, a removed
  element or a changed URL), explained in the PR.
- The PR title becomes the commit on `main` (squash merge).

Every pull request:

- builds with 0 SUSHI errors and 0 QA errors (CI checks it);
- lists any warning left on purpose, with the reason;
- has one approval from someone other than the author.

## The IG describes the backend

The IG must describe what the backend really does.

- **Every change to a profile states which backend version produces it**
  (commit or release of `emr-backend`) in the PR description and in
  `input/pagecontent/changes.md`.
- Don't invent. If the code and the IG disagree, or something is unclear,
  add it to `docs/open-questions.md` with the backend file and line.
- When the backend must change, write it in `docs/backend-follow-ups.md`.
- Never use a client's brand name. Write "HISP EHR" or "the EHR".
- Examples use synthetic data only: obviously fake names, ids and phone
  numbers. Never real patient data.
- Country-specific material goes in clearly marked country sections.
