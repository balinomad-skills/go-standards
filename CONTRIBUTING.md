# Contributing

This repository publishes one Agent Skill under `go-standards/`. A skill is valid with only `go-standards/SKILL.md`. A skill may also include `references/*.md` files that a model reads on demand. Repository files stay outside that folder. Contributions follow the same structural conventions the skill enforces on itself.

## Before opening a pull request

- Search existing issues first. Open an issue before a large change, so the scope can be agreed before the work is done.
- Keep each pull request to one concern. A content change and a repository tooling change belong in separate pull requests.
- **A wrong or outdated claim**: open an issue first if you are not certain of the fix, a pull request directly if you are. Cite a source (a release note, official documentation) for anything version-specific.
- **Missing coverage**: open an issue describing the gap before writing the content, so the scope can be agreed before the work is done.
- **Style or formatting only**: fine to submit directly.
- Do not assert a tool behavior or a rule effect without a citation, an executed check, or a direct artifact.
- Do not include credentials, tokens, personal paths, or private project data in issues, pull requests, tests, or commits.

## Structural rules this project holds itself to

- Each file under `references/` covers exactly one topic. If a change spans two topics, split it across two files.
- Every `references/*.md` file has a row in `SKILL.md`'s routing table. Adding a new reference file without a routing row is treated as incomplete.
- Rules are stated imperatively ("Always...", "Never...") with a concrete example, a good and bad pair where practical. A rule with no measurable condition is not a rule: "write clean code" fails this, "keep cyclomatic complexity under 15" passes.
- Every rule has exactly one owning file. Only the owning file states the rule as a requirement. If two files need the same rule, one owns it and the other cross-references it.
- A second file may restate an owned rule as an application, example, or failure case. This is allowed only when the second file approaches the topic from a different task angle, such as review, migration, or audit. The restatement must not add or change a requirement, and it must name the owning file. The restating file states its task angle in its opening paragraph and is routed only for that angle.
- `go-standards/SKILL.md`'s `name:` field matches the folder it lives in, exactly. A mismatch breaks skill discovery silently, with nothing to point at when it happens.
- `go-standards/SKILL.md` declares `license: MIT` at the top level, outside `metadata`. The generated repository ships an MIT license, and the manifest must agree with it.
- `SKILL.md`'s `description:` states the trigger condition in its first sentence, and includes at least one explicit exclusion ("Does not apply to...").
- `SKILL.md`'s `metadata.version` is unquoted. `metadata.updated`, when present, is quoted, for example `updated: "2026-12-18"`, because a YAML 1.1 parser parses an unquoted date as a date object.
- `SKILL.md`'s body stays under 500 lines. Anything longer belongs in `references/`, loaded on demand, not in the file every session pays for whether it is needed or not.

## Markdown conventions

- Use one H1 per file.
- Fence code blocks and name the language.
- Use `-` for unordered lists.
- Do not use em dashes.
- Keep each paragraph on one source line. Do not wrap prose manually.
- Do not use horizontal rules between sections.
- Do not use bold text as a heading substitute.

CI runs ShellCheck, the structural check, the SkillMD lint, the link check, the release tools check, and the Agent Skills validator on every pull request. You can run the structural check locally before you push.

| Check            | What it verifies                                                                                                         | Failure meaning                                             |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------- |
| ShellCheck       | Shell syntax and common mistakes in `scripts/*.sh`.                                                                      | A copied script may fail at runtime or behave unexpectedly. |
| Structural check | `SKILL.md` frontmatter, `license: MIT`, routing rows, cross-references when `references/` exists, and no symbolic links. | The skill structure or its reference links are invalid.     |
| SkillMD lint     | `SKILL.md` against the SkillMD specification, with warnings treated as errors.                                           | The skill would fail its published listing and audit.       |
| Skills validator | The skill directory against the official Agent Skills specification.                                                     | The skill does not conform to the open standard.            |
| Link check       | Markdown links across the repository.                                                                                    | A link points to a missing target.                          |
| Release tools    | Builds the release assets, runs actionlint, and checks their structure.                                                  | A release would publish a broken or incomplete artifact.    |

CI does not check content accuracy, duplication, SKILL.md body length, naming, description rules, or Markdown style. Those are a human review step.

The single-page `.txt` carries `SKILL.md` and `references/*.md` only. Any other file in the skill folder appears in the ZIP only.

## Workflow action pins

Third-party GitHub Actions are pinned to full release tags, for example `actions/checkout@v7.0.1`. Do not use floating major tags or commit SHAs. Dependabot updates the pins monthly. `scripts/check-action-pins.sh` enforces this rule in CI.

## Review

Pull requests are reviewed for trigger design, scope, inter-file overlap, routing, and content quality before merge. This can take a few days for anything beyond a small factual fix.

## Documentation changes

Update `CHANGELOG.md`, `README.md`, and relevant docs when a change affects users. State what changed and why. If no documentation change is needed, note that in the pull request.

## Versioning

This skill follows [Semantic Versioning](https://semver.org/). `metadata.version` in `go-standards/SKILL.md` holds the bare version, for example `1.0.0`, with no `v` prefix. Release tags add the prefix, for example `v1.0.0`.

- **MAJOR**: guidance that users depend on is removed or reversed, or the routing and always-on behavior changes in a way that invalidates results produced under the previous version.
- **MINOR**: new guidance, a new reference file, or new task coverage is added without invalidating existing behavior.
- **PATCH**: a correction that does not change what the skill tells a model to do, such as a typo, a broken link, or a factually wrong claim.

Record the version in `CHANGELOG.md` in the same pull request. The release tag and the `metadata.version` value must describe the same release.

Before pushing a release tag, run the same check the release workflow runs:

```bash
bash scripts/check-version.sh --tag vX.Y.Z
```

The script validates `metadata.version`, the top `CHANGELOG.md` section, and the tag. The release workflow repeats the check against the tagged commit and refuses to publish when the values differ. Tags are protected, so validate before pushing.

`scripts/SCRIPT-VERSION` is a managed file. Do not edit it in this repository.
It is independent of the skill release version. A script that is local to this
repository does not change the value.

## Releasing

A release is separate from the Go review. After the version, `CHANGELOG.md`, and metadata are merged, run `bash scripts/check-version.sh --tag vX.Y.Z` with the release version, then create an annotated tag at that commit and push it. The Release workflow runs CI, builds `go-standards.zip` and `go-standards.txt`, and attaches them to the GitHub release.

## Tracking Go releases

This skill follows Go's release cadence. Update the skill after each `goX.Y.0` release, expected in February and August. Audit each new `goX.Y.Z` release newer than `metadata.go_reviewed`, but change the skill only when the release notes name a package, command, or tool behavior that a file under `go-standards/` documents, and the change makes that documented claim wrong, incomplete, or newly available. A security fix qualifies only when it changes a claim the skill makes; a fix that patches an implementation without changing documented behavior qualifies nothing.

### Checking a release

1. Record the facts before reading any skill file: the release version, its official date from the [release history](https://go.dev/doc/devel/release), whether it carries security fixes, and the packages and commands the notes name. Cite the release history page and the milestone in the pull request or issue that records the audit.
2. Classify the release. A `goX.Y.0` release gets the minor checklist. A `goX.Y.Z` release newer than `metadata.go_reviewed` gets the patch checklist; an older patch release is already covered and is skipped.
3. Derive the affected files by searching, not from a stored list. Search `go-standards/` for the package import path, the exported symbol, the tool or command name, and the release note wording, for example `grep -rln 'net/http' go-standards/`. Confirm against the routing table in `SKILL.md` that no task angle is missed.
4. Read each affected claim and decide whether it is still true, now wrong, newly available, or a coverage gap. A gap is an issue, not an edit in the same pull request.
5. Record one outcome per affected claim: no change, correction, addition, or removal. Keep the audit trail in the pull request, or in an issue when the audit produces no change. Do not add release citations, verification notes, or version-basis sections to `go-standards/`.

### Checklist for a new Go minor

1. Read the release notes: language, tools, runtime, compiler, linker, standard library.
2. Update `references/modernize.md` and the affected reference files.
3. Update version gates and examples, including the `toolchain` example in `references/toolchain.md` and the version example in `references/project-context.md`.
4. Update the CI matrix example in `references/ci.md`.
5. Update `metadata.go_reviewed` and `metadata.updated` in `go-standards/SKILL.md`, the coverage baseline line in the same file, and the review line in `README.md`.

### Checklist for a new Go patch

1. Record the facts and derive the affected files as described in Checking a release.
2. Read each affected claim and decide whether it is still true, now wrong, newly available, or a coverage gap.
3. If every claim is still true and the Go release requires no new coverage, record `no change` in an issue. Otherwise, correct, add, or remove the affected claims. File a coverage gap as an issue. Do not add coverage for the gap in the same pull request.
4. Update `metadata.go_reviewed`, `metadata.updated`, the coverage baseline line in `go-standards/SKILL.md`, and the review line in `README.md`. Update all four after every review, even when you edit no reference file.

## Verifying a change before submitting

```bash
bash scripts/structural-check.sh
```

This runs the structural check described above. It checks `SKILL.md` frontmatter and, when `references/` exists, routing rows and cross-references. It rejects symbolic links inside the skill folder. A single `SKILL.md` with no `references/` directory is valid. Fix whatever the check reports before opening the pull request. CI runs ShellCheck, the structural check, the SkillMD lint, the link check, the release tools check, and the Agent Skills validator on the pull request.

Before a release that changes a version claim, also run `grep -rn` for the previous `go_reviewed` value across `go-standards/` and `README.md`, and confirm that the review line in `README.md` matches the coverage baseline in `SKILL.md`.
