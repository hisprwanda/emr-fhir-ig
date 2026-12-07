# Releasing the IG

## Where it is published

- Site: `https://fhir.hisprwanda.org/ehr/`, the same address as the
  canonical URL, so every canonical URL of a profile or code system opens
  its page.
- Hosting: GitHub Pages, by `.github/workflows/publish.yml`.
- Package: `org.hisprwanda.fhir.ehr`, attached to each GitHub release as
  `package.tgz`.

The names are provisional while the API is in development (see
`docs/naming-proposal.md`). After the first release that the backend uses in
production, the canonical URL and the package id **never** change.

## One-time setup

1. In the GitHub repository, **Settings → Pages → Source: GitHub Actions**.
2. DNS for `hisprwanda.org`: add a `CNAME` record
   `fhir` → `<github-owner>.github.io` (the account or organization that owns
   the repository).
3. In **Settings → Pages → Custom domain**, enter `fhir.hisprwanda.org`, wait
   for the DNS check, then tick **Enforce HTTPS**.
4. Optional: verify the domain for the organization in GitHub
   (Settings → Pages → Verified domains) so no one else can claim it.

`input/CNAME` holds the domain; the publish workflow copies it into the site.

## Versions

The IG uses `MAJOR.MINOR.PATCH`, in `sushi-config.yaml` (`version`).

| Change | Version |
|---|---|
| A change that can break a receiver: an element removed, a cardinality made tighter, a code or identifier system renamed, a profile removed | MAJOR |
| New profile, new Must Support element, new example, new page, a looser rule | MINOR |
| Text, typo, example fix | PATCH |

While the version is `0.x`, MINOR may also break things; say so in
`changes.md`.

### Tied to the backend

The backend says which IG version it produces, and the IG says which backend
version produces it:

- Each IG release lists in `input/pagecontent/changes.md` the backend version
  (tag or commit) whose mappers it describes.
- The backend pins the IG package version it validates against (see
  `docs/backend-integration.md`).
- A backend change that changes the FHIR output needs an IG change first:
  IG PR → IG release → backend bumps the pinned IG version in the same PR as
  the mapper change.

## Making a release

1. On a branch `release/ig-X.Y.Z`:
   - set `version: X.Y.Z` in `sushi-config.yaml`;
   - set `releaseLabel` (for example `draft`, `ballot`, `trial-use`);
   - for a non-draft release, `status: active`;
   - add the section `### X.Y.Z` at the top of
     `input/pagecontent/changes.md`, with the backend version;
   - `make build validate-examples` must show 0 errors.
2. Open a PR (`chore(release): X.Y.Z`), get it reviewed, merge into `main`.
3. Tag the merge commit and push the tag:

   ```
   git tag -a vX.Y.Z -m "IG X.Y.Z"
   git push origin vX.Y.Z
   ```

4. The publish workflow checks the tag matches `version`, builds, deploys the
   site and creates the GitHub release with `package.tgz`.
5. After the release, set `version` to the next number and `releaseLabel:
   ci-build` on `main`.

Every push to `main` also publishes, so the site always shows the latest
`main`.

## Not done yet

- **Version history pages.** Only the latest version is online; older
  versions are in the GitHub releases. When a second version is needed
  online, publish each release under `/ehr/X.Y.Z/` and add a
  `package-list.json` (the HL7 publication history format).
- **FHIR package registry.** The package can be published to
  [packages.fhir.org](https://packages.fhir.org) by listing the release
  `package.tgz` there. Not done while the names are provisional.
