# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/).

## [1.2.2] - 2026-12-16

### Changed

- Coverage baseline reviewed against Go 1.27.5.

### Fixed

- Removed the `gh` workflow-log troubleshooting instruction from the CI reference. It was the only path by which third-party text entered the agent's context (Snyk W011).
- Removed the `gh release create` instruction and changed the GoReleaser inventory invocation to a local snapshot build, so the skill documents no command that publishes to a shared remote system (Snyk W013).
- Removed the Git-write instructions from the dependency, project-structure, and toolchain guidance.
- Replaced `go tool golangci-lint` with the vendor's pinned binary and updated the tool pinning guidance. The vendor warns against source builds.
- Clarified the CI matrix guidance. Pinned exact Go versions and a matrix that uses `go.mod` and `stable` are both valid. A `go-version` value such as `1.27` can resolve to an older patch than the version in `go.mod` and cause a `GOTOOLCHAIN=local` build failure.

## [1.2.1] - 2026-12-12

### Added

- A CI check that enforces full release tags for third-party GitHub Actions, with the rule documented in `CONTRIBUTING.md`.

### Changed

- Converted spelling to US English across the skill and project documentation.

### Fixed

- Corrected the action pinning guidance to require full release tags. The previous "stable major tag at minimum" rule was a defect, not a supported behavior: major tags are mutable and are not a stable pin. All example pins and the common-mistakes table now use full release tags.
- Restricted the release workflow example trigger to version tags (`v[0-9]*`) instead of any `v*` tag.
- Corrected the SkillMD install command and scope wording.

## [1.2.0] - 2026-12-03

### Added

- A package and dependency selection reference covering standard-library-first choices, third-party package evaluation, and dependency hygiene.
- A tool inventory in the toolchain reference covering build, formatting, linting, security, testing, performance, and release tools, with pin sources and minimum Go versions.
- Security guidance on unsafe `filepath.Join` use for untrusted paths, with `os.Root` as the Go 1.24+ confinement mechanism.
- Install instructions for skills.sh and SkillMD.
- A non-strict alternative format for modernization guidance.
- Top-level MIT license metadata and a structural check that enforces it.
- Independent script versioning in `scripts/SCRIPT-VERSION`.

### Changed

- Reference routing now applies every matching topic row, and package selection routes to `references/packages.md`.
- Package selection guidance moved from the toolchain reference to `references/packages.md`.
- Toolchain guidance now pins Go tools through the `tool` and `toolchain` directives and reserves `@latest` for explicit upgrades.
- CI examples now use `go-version-file: go.mod`, a `1.26` and `1.27` matrix without `stable`, and a pinned GoReleaser `v2.20.3`.
- `govulncheck` and `benchstat` examples now run through `go tool`.
- Repository scripts now use the fixed `go-standards` directory name and a shared `scripts/SCRIPT-VERSION`.
- Panic guidance now distinguishes unrecoverable programmer errors from library errors.
- Session output for non-strict alternatives now uses compatible and newer-alternative blocks.
- Removed unused `metadata.tags` from `SKILL.md`.

### Fixed

- Corrected claims about `encoding/json` v1 compatibility, Go 1.27 type inference, generic dispatch costs, reflection performance, `ServeMux` pattern precedence, `http.Client` connection pooling, map iteration order, deferred mutex capture, and test cleanup behavior.
- Corrected the Go 1.27 `embedlit` modernizer description.
- Corrected the `govulncheck` suppression guidance and the issue template example.
- Corrected the `go.mod` module path release signal.
- Corrected unsupported superlatives in the database, performance, and pitfalls references.

## [1.1.0] - 2026-11-27

### Added

- Closed the remaining Go 1.24 to Go 1.27 gaps: `os.Root`, `runtime.AddCleanup`, `weak`, `unique`, `crypto/rand.Text`, post-quantum cryptography (`crypto/mlkem`, `crypto/mldsa`, `crypto/hpke`), FIPS 140-3, `http.CrossOriginProtection`, `sync.WaitGroup.Go`, `testing/cryptotest`, `strings.CutLast`, `bytes.CutLast`, self-referential generic constraints, promoted fields in struct literals, `slog.NewMultiHandler`, `slog.GroupAttrs`, `slog.DiscardHandler`, `encoding/json/v2` streaming entry points, and Go 1.26 and Go 1.27 `net/http` additions.
- Expanded synctest coverage in `testing.md`, including `synctest.Sleep` and `httptest.NewTestServer`.
- Toolchain coverage for the `go.mod` `toolchain` directive, `GOTOOLCHAIN`, `GOFIPS140`, `GOEXPERIMENT=nojsonv2`, and Green Tea GC.
- Go 1.27 `gofmt` alignment, `go mod tidy` require-block merging, and the `stdversion` and `printf` vet checks.
- CI matrix coverage for Go 1.26 and Go 1.27.
- A Go release tracking checklist in `CONTRIBUTING.md`.

### Changed

- Expanded the security, concurrency, testing, performance, generics, encoding, HTTP, toolchain, build, database, project-context, observability, error-handling, and pitfalls references.
- Coverage baseline is now Go 1.21 through Go 1.27, reviewed against Go 1.27.4.

### Fixed

- Replaced the stale `version.go` Go version source with the `go.mod` `toolchain` directive and `GOTOOLCHAIN`.
- Removed the stale "when stable" wording for `encoding/json/v2`.

## [1.0.0] - 2026-11-26

Initial release.
