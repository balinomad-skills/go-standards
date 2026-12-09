# Maintenance rules for `go-standards`

These rules are permanent and topic-specific. They apply to every change to `go-standards`. This file is not part of the skill and is not uploaded with it.

Permanent process rules live in `docs/process.md`.

## Content audit checks

- For each audit, verify every Go version gate in the stated coverage baseline, not only the newest Go version.
- For tool claims, verify the tool name, invocation form, and pin source against the tool inventory table in `references/toolchain.md`.

## Skill content rules

- Do not add citations, source notes, version-basis sections, verification sections, `unconfirmed` labels, or reviewer-facing material to `go-standards/`.
- Do not remove a verified claim merely because it has no in-skill citation.
- Keep corrections and removals limited to the affected statements. Do not rewrite unaffected text.
- When a correction changes a rule or recommendation, update every file under `go-standards/references/` that repeats it.

## Audit and versioning

After each audit, update the skill version, `updated` date, and `go_reviewed` value.

## Skill metadata and coverage

Confirm during each audit:

- Every metadata field this skill declares is accurate and current.
- `go_reviewed` names a Go release that exists.
- `go_reviewed` matches the release used for the review.
- The review date in the Scope section matches the official release date for `go_reviewed`.
- The coverage baseline is accurate.

Correct a wrong value in `SKILL.md`. Do not add source notes to the frontmatter.
